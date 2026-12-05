// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// @notice Minimal view of the Binance Agent ID registry (ERC-721).
interface IAgentId {
    function balanceOf(address owner) external view returns (uint256);
}

/// @title Bond Your Agent Promise
/// @notice Agent ID holders lock a small BNB bond behind a promise to another
///         Agent ID holder. Fulfilment returns the bond to the maker; a
///         missed deadline pays it to the counterparty. Kept/broken history
///         is recorded against the (non-transferable) Agent ID identity.
/// @dev No owner, no admin withdrawal, no approvals, no upgrade path.
///      Payouts use pull payments (`credits` + `withdraw`) so a reverting
///      receiver can never block settlement. Promise text itself is hashed
///      on-chain (`termsHash`); the human-readable title travels in the
///      creation event only, keeping storage (and deployment gas) small.
contract BondYourAgentPromise {
    enum Status {
        None,
        Open, // created, waiting for counterparty to accept
        Active, // accepted, bond locked until settlement
        Kept, // counterparty confirmed fulfilment
        Broken, // deadline passed, counterparty claimed the bond
        Cancelled // maker withdrew before acceptance
    }

    struct Promise {
        address maker;
        address counterparty;
        uint128 bond;
        uint64 deadline;
        Status status;
        bytes32 termsHash;
    }

    struct Reputation {
        uint32 created;
        uint32 accepted;
        uint32 kept;
        uint32 broken;
    }

    /// @notice Binance Agent ID registry on BNB Chain:
    ///         0x60b9262456de011f7d15a54cdd8c48baaa8b022f
    IAgentId public immutable agentId;

    uint256 public constant MAX_BOND = 1 ether;
    uint256 public constant MIN_DURATION = 1 hours;
    uint256 public constant MAX_DURATION = 90 days;

    Promise[] private _promises;

    /// @notice Pull-payment balances, in wei.
    mapping(address => uint256) public credits;
    mapping(address => Reputation) private _reputation;
    mapping(address => bool) private _seenAgent;

    /// @notice Distinct Agent ID addresses that have created or accepted a
    ///         promise. Readable on-chain for hackathon eligibility checks.
    uint256 public distinctAgentCount;

    uint256 private _guard = 1;

    event PromiseCreated(
        uint256 indexed id,
        address indexed maker,
        address indexed counterparty,
        uint256 bond,
        uint64 deadline,
        bytes32 termsHash,
        string title
    );
    event PromiseAccepted(uint256 indexed id, address indexed counterparty);
    event PromiseKept(uint256 indexed id, address indexed maker, uint256 bond);
    event PromiseBroken(uint256 indexed id, address indexed maker, address indexed counterparty, uint256 bond);
    event PromiseCancelled(uint256 indexed id, address indexed maker, uint256 bond);
    event Withdrawn(address indexed account, uint256 amount);

    error NotAgentIdHolder(address account);
    error InvalidCounterparty();
    error InvalidBond();
    error InvalidDeadline();
    error InvalidStatus(uint256 id, Status status);
    error NotMaker(uint256 id);
    error NotCounterparty(uint256 id);
    error DeadlinePassed(uint256 id);
    error DeadlineNotReached(uint256 id);
    error NothingToWithdraw();
    error TransferFailed();
    error Reentrant();

    modifier nonReentrant() {
        if (_guard != 1) revert Reentrant();
        _guard = 2;
        _;
        _guard = 1;
    }

    constructor(address agentIdRegistry) {
        agentId = IAgentId(agentIdRegistry);
    }

    // ------------------------------------------------------------------
    // Core flow
    // ------------------------------------------------------------------

    /// @notice Create a promise and lock the BNB bond sent with the call.
    /// @param counterparty Agent ID holder who must accept and later judge.
    /// @param deadline Unix time by which the promise must be fulfilled.
    /// @param termsHash keccak256 of the full promise text.
    /// @param title Short human-readable title (event log only).
    function createPromise(address counterparty, uint64 deadline, bytes32 termsHash, string calldata title)
        external
        payable
        returns (uint256 id)
    {
        _requireHolder(msg.sender);
        if (counterparty == address(0) || counterparty == msg.sender) revert InvalidCounterparty();
        if (msg.value == 0 || msg.value > MAX_BOND) revert InvalidBond();
        if (deadline < block.timestamp + MIN_DURATION || deadline > block.timestamp + MAX_DURATION) {
            revert InvalidDeadline();
        }

        id = _promises.length;
        _promises.push(
            Promise({
                maker: msg.sender,
                counterparty: counterparty,
                bond: uint128(msg.value),
                deadline: deadline,
                status: Status.Open,
                termsHash: termsHash
            })
        );
        _reputation[msg.sender].created += 1;
        _touch(msg.sender);

        emit PromiseCreated(id, msg.sender, counterparty, msg.value, deadline, termsHash, title);
    }

    /// @notice Counterparty accepts; from here the bond can only settle as
    ///         Kept (counterparty confirms) or Broken (deadline missed).
    function acceptPromise(uint256 id) external {
        Promise storage p = _get(id);
        if (p.status != Status.Open) revert InvalidStatus(id, p.status);
        if (msg.sender != p.counterparty) revert NotCounterparty(id);
        if (block.timestamp >= p.deadline) revert DeadlinePassed(id);
        _requireHolder(msg.sender);

        p.status = Status.Active;
        _reputation[msg.sender].accepted += 1;
        _touch(msg.sender);

        emit PromiseAccepted(id, msg.sender);
    }

    /// @notice Maker cancels before acceptance; bond becomes withdrawable.
    function cancelPromise(uint256 id) external {
        Promise storage p = _get(id);
        if (p.status != Status.Open) revert InvalidStatus(id, p.status);
        if (msg.sender != p.maker) revert NotMaker(id);

        p.status = Status.Cancelled;
        credits[p.maker] += p.bond;

        emit PromiseCancelled(id, p.maker, p.bond);
    }

    /// @notice Counterparty confirms the promise was kept; bond returns to
    ///         the maker as a pull-payment credit.
    function confirmKept(uint256 id) external {
        Promise storage p = _get(id);
        if (p.status != Status.Active) revert InvalidStatus(id, p.status);
        if (msg.sender != p.counterparty) revert NotCounterparty(id);

        p.status = Status.Kept;
        _reputation[p.maker].kept += 1;
        credits[p.maker] += p.bond;

        emit PromiseKept(id, p.maker, p.bond);
    }

    /// @notice After the deadline, counterparty claims the bond of a promise
    ///         that was never confirmed kept.
    function claimBroken(uint256 id) external {
        Promise storage p = _get(id);
        if (p.status != Status.Active) revert InvalidStatus(id, p.status);
        if (msg.sender != p.counterparty) revert NotCounterparty(id);
        if (block.timestamp <= p.deadline) revert DeadlineNotReached(id);

        p.status = Status.Broken;
        _reputation[p.maker].broken += 1;
        credits[p.counterparty] += p.bond;

        emit PromiseBroken(id, p.maker, p.counterparty, p.bond);
    }

    /// @notice Withdraw accumulated pull-payment credits.
    function withdraw() external nonReentrant {
        uint256 amount = credits[msg.sender];
        if (amount == 0) revert NothingToWithdraw();
        credits[msg.sender] = 0;

        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();

        emit Withdrawn(msg.sender, amount);
    }

    // ------------------------------------------------------------------
    // Views
    // ------------------------------------------------------------------

    function promiseCount() external view returns (uint256) {
        return _promises.length;
    }

    function getPromise(uint256 id) external view returns (Promise memory) {
        return _get(id);
    }

    function reputationOf(address account) external view returns (Reputation memory) {
        return _reputation[account];
    }

    function hasInteracted(address account) external view returns (bool) {
        return _seenAgent[account];
    }

    function isAgentIdHolder(address account) external view returns (bool) {
        return agentId.balanceOf(account) > 0;
    }

    // ------------------------------------------------------------------
    // Internals
    // ------------------------------------------------------------------

    function _get(uint256 id) internal view returns (Promise storage p) {
        if (id >= _promises.length) revert InvalidStatus(id, Status.None);
        p = _promises[id];
    }

    function _requireHolder(address account) internal view {
        if (agentId.balanceOf(account) == 0) revert NotAgentIdHolder(account);
    }

    function _touch(address account) internal {
        if (!_seenAgent[account]) {
            _seenAgent[account] = true;
            distinctAgentCount += 1;
        }
    }
}
