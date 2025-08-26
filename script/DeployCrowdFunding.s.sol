// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/CrowdFunding.sol";
import "./HelperConfig.s.sol";

contract DeployCrowdFunding is Script {
    function run() external returns (CrowdFunding) {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory config = helperConfig.getActiveConfig();

        vm.startBroadcast();
        CrowdFunding crowdFunding = new CrowdFunding(config.goal, config.duration);
        vm.stopBroadcast();

        return crowdFunding;
    }
}
