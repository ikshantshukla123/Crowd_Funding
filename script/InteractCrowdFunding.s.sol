// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/CrowdFunding.sol";

contract InteractCrowdFunding is Script {
    CrowdFunding crowdFunding;

    // 👇 replace with your deployed contract address
    address constant CROWDFUND_ADDRESS = 0xBcd73917949F5e0A4980DFE4700031d3e962cf53;

    function setUp() public {
        crowdFunding = CrowdFunding(payable(CROWDFUND_ADDRESS));
    }

    function contribute() public {
        vm.startBroadcast();
        crowdFunding.contribute{value: 0.01 ether}(); // send 0.01 ETH
        vm.stopBroadcast();
    }

    function withdraw() public {
        vm.startBroadcast();
        crowdFunding.withdraw();
        vm.stopBroadcast();
    }

    function refund() public {
        vm.startBroadcast();
        crowdFunding.refund();
        vm.stopBroadcast();
    }
}
