// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {BondYourAgentPromise} from "../src/BondYourAgentPromise.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Deployment script — NOT run during local development.
///         Requires Tatang's explicit approval and a funded deployer key
///         supplied via the environment at deploy time only.
///         BNB Chain mainnet Agent ID registry:
///         0x60b9262456de011f7d15a54cdd8c48baaa8b022f
contract Deploy {
    Vm internal constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    address internal constant AGENT_ID_REGISTRY = 0x60b9262456de011f7d15a54cdd8c48baaa8b022f;

    function run() external returns (BondYourAgentPromise deployed) {
        vm.startBroadcast();
        deployed = new BondYourAgentPromise(AGENT_ID_REGISTRY);
        vm.stopBroadcast();
    }
}
