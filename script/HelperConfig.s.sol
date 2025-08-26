
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";

contract HelperConfig is Script {
    struct NetworkConfig {
        uint256 goal;
        uint256 duration;
    }

    NetworkConfig public activeNetworkConfig;

    constructor() {
        // If we are on local anvil chain → default values
        if (block.chainid == 31337) {
            activeNetworkConfig = getAnvilConfig();
        } else {
            activeNetworkConfig = getTestnetConfig();
        }
    }

    function getAnvilConfig() internal pure returns (NetworkConfig memory) {
        return NetworkConfig({
            goal: 5 ether,
            duration: 1 days
        });
    }

    function getTestnetConfig() internal pure returns (NetworkConfig memory) {
        return NetworkConfig({
            goal: 1 ether,      // smaller for testing
            duration: 2 days
        });
    }
    function getActiveConfig() external view returns (NetworkConfig memory) {
    return activeNetworkConfig;
}
}
