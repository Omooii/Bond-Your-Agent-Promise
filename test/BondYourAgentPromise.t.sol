// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {BondYourAgentPromise} from "../src/BondYourAgentPromise.sol";

interface Vm {
    function prank(address) external;
    function deal(address, uint256) external;
    function warp(uint256) external;
    function expectRevert(bytes calldata) external;
}

contract MockAgentId {
    mapping(address => uint256) public balanceOf;

    function mint(address to) external {
        balanceOf[to] += 1;
    }
}

/// @dev Holder contract that tries to re-enter withdraw() on payout.
contract ReentrantClaimer {
    BondYourAgentPromise public target;
    bool public reentryBlocked;

    constructor(BondYourAgentPromise _target) {
        target = _target;
    }

    function create(address counterparty, uint64 deadline) external payable returns (uint256) {
        return target.createPromise{value: msg.value}(counterparty, deadline, bytes32("terms"), "reentry probe");
    }

    function attackWithdraw() external {
        target.withdraw();
    }

    receive() external payable {
        try target.withdraw() {
            reentryBlocked = false;
        } catch {
            reentryBlocked = true;
        }
    }
}

contract BondYourAgentPromiseTest {
    Vm internal constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    MockAgentId internal registry;
    BondYourAgentPromise internal bond;

    address internal maker = address(0xA11CE);
    address internal counterparty = address(0xB0B);
    address internal outsider = address(0xBAD);

    uint64 internal deadline;

    function setUp() public {
        registry = new MockAgentId();
        bond = new BondYourAgentPromise(address(registry));
        registry.mint(maker);
        registry.mint(counterparty);
        vm.deal(maker, 10 ether);
        vm.deal(counterparty, 10 ether);
        vm.deal(outsider, 10 ether);
        deadline = uint64(block.timestamp + 1 days);
    }

    // --- helpers -------------------------------------------------------

    function _create() internal returns (uint256 id) {
        vm.prank(maker);
        id = bond.createPromise{value: 0.1 ether}(counterparty, deadline, keccak256("ship it"), "Ship it");
    }

    function _createAndAccept() internal returns (uint256 id) {
        id = _create();
        vm.prank(counterparty);
        bond.acceptPromise(id);
    }

    function _assertEq(uint256 a, uint256 b, string memory what) internal pure {
        require(a == b, what);
    }

    // --- tests ---------------------------------------------------------

    function testNonHolderCannotCreate() public {
        vm.prank(outsider);
        vm.expectRevert(
            abi.encodeWithSelector(BondYourAgentPromise.NotAgentIdHolder.selector, outsider)
        );
        bond.createPromise{value: 0.1 ether}(counterparty, deadline, bytes32(0), "nope");
    }

    function testNonHolderCannotAccept() public {
        address fakeCounterparty = address(0xFA7E);
        vm.prank(maker);
        uint256 id = bond.createPromise{value: 0.1 ether}(fakeCounterparty, deadline, bytes32(0), "x");
        vm.prank(fakeCounterparty);
        vm.expectRevert(
            abi.encodeWithSelector(BondYourAgentPromise.NotAgentIdHolder.selector, fakeCounterparty)
        );
        bond.acceptPromise(id);
    }

    function testHolderCreatesAndCounterpartyAccepts() public {
        uint256 id = _createAndAccept();
        BondYourAgentPromise.Promise memory p = bond.getPromise(id);
        require(p.maker == maker && p.counterparty == counterparty, "parties");
        _assertEq(p.bond, 0.1 ether, "bond locked");
        require(p.status == BondYourAgentPromise.Status.Active, "active");
        _assertEq(address(bond).balance, 0.1 ether, "escrow balance");
    }

    function testFulfilmentReturnsBondToMaker() public {
        uint256 id = _createAndAccept();
        vm.prank(counterparty);
        bond.confirmKept(id);

        _assertEq(bond.credits(maker), 0.1 ether, "maker credited");
        _assertEq(bond.reputationOf(maker).kept, 1, "kept count");

        uint256 before = maker.balance;
        vm.prank(maker);
        bond.withdraw();
        _assertEq(maker.balance, before + 0.1 ether, "maker paid");
        _assertEq(bond.credits(maker), 0, "credit cleared");
    }

    function testTimeoutPaysCounterparty() public {
        uint256 id = _createAndAccept();

        // Too early: must revert.
        vm.prank(counterparty);
        vm.expectRevert(abi.encodeWithSelector(BondYourAgentPromise.DeadlineNotReached.selector, id));
        bond.claimBroken(id);

        vm.warp(deadline + 1);
        vm.prank(counterparty);
        bond.claimBroken(id);

        _assertEq(bond.credits(counterparty), 0.1 ether, "counterparty credited");
        _assertEq(bond.reputationOf(maker).broken, 1, "broken count");

        uint256 before = counterparty.balance;
        vm.prank(counterparty);
        bond.withdraw();
        _assertEq(counterparty.balance, before + 0.1 ether, "counterparty paid");
    }

    function testDoubleSettleBlocked() public {
        uint256 id = _createAndAccept();
        vm.prank(counterparty);
        bond.confirmKept(id);

        vm.warp(deadline + 1);
        vm.prank(counterparty);
        vm.expectRevert(
            abi.encodeWithSelector(
                BondYourAgentPromise.InvalidStatus.selector, id, BondYourAgentPromise.Status.Kept
            )
        );
        bond.claimBroken(id);

        vm.prank(counterparty);
        vm.expectRevert(
            abi.encodeWithSelector(
                BondYourAgentPromise.InvalidStatus.selector, id, BondYourAgentPromise.Status.Kept
            )
        );
        bond.confirmKept(id);
    }

    function testCancelBeforeAcceptRefundsMaker() public {
        uint256 id = _create();
        vm.prank(maker);
        bond.cancelPromise(id);
        _assertEq(bond.credits(maker), 0.1 ether, "refund credited");

        vm.prank(counterparty);
        vm.expectRevert(
            abi.encodeWithSelector(
                BondYourAgentPromise.InvalidStatus.selector, id, BondYourAgentPromise.Status.Cancelled
            )
        );
        bond.acceptPromise(id);
    }

    function testOnlyCounterpartyJudges() public {
        uint256 id = _createAndAccept();
        vm.prank(maker);
        vm.expectRevert(abi.encodeWithSelector(BondYourAgentPromise.NotCounterparty.selector, id));
        bond.confirmKept(id);
    }

    function testReentrancyAttemptFails() public {
        ReentrantClaimer attacker = new ReentrantClaimer(bond);
        registry.mint(address(attacker));
        vm.deal(address(this), 1 ether);
        uint256 id = attacker.create{value: 0.1 ether}(counterparty, deadline);

        vm.prank(counterparty);
        bond.acceptPromise(id);
        vm.prank(counterparty);
        bond.confirmKept(id);

        attacker.attackWithdraw();
        require(attacker.reentryBlocked(), "reentry must be blocked");
        _assertEq(address(attacker).balance, 0.1 ether, "paid exactly once");
        _assertEq(bond.credits(address(attacker)), 0, "no residual credit");
    }

    function testDistinctCounterIncrementsOncePerAddress() public {
        _assertEq(bond.distinctAgentCount(), 0, "starts at zero");
        _create();
        _assertEq(bond.distinctAgentCount(), 1, "maker counted");
        _create(); // same maker again
        _assertEq(bond.distinctAgentCount(), 1, "maker not double counted");

        vm.prank(counterparty);
        bond.acceptPromise(0);
        _assertEq(bond.distinctAgentCount(), 2, "counterparty counted");
        vm.prank(counterparty);
        bond.acceptPromise(1);
        _assertEq(bond.distinctAgentCount(), 2, "counterparty not double counted");
        require(bond.hasInteracted(maker) && bond.hasInteracted(counterparty), "seen flags");
    }

    function testBondAndDeadlineBounds() public {
        vm.prank(maker);
        vm.expectRevert(abi.encodeWithSelector(BondYourAgentPromise.InvalidBond.selector));
        bond.createPromise{value: 0}(counterparty, deadline, bytes32(0), "zero");

        vm.prank(maker);
        vm.expectRevert(abi.encodeWithSelector(BondYourAgentPromise.InvalidBond.selector));
        bond.createPromise{value: 1.1 ether}(counterparty, deadline, bytes32(0), "too big");

        vm.prank(maker);
        vm.expectRevert(abi.encodeWithSelector(BondYourAgentPromise.InvalidDeadline.selector));
        bond.createPromise{value: 0.1 ether}(counterparty, uint64(block.timestamp + 10 minutes), bytes32(0), "soon");
    }
}
