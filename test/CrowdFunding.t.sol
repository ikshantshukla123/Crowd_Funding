
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/CrowdFunding.sol";

contract CrowdFundingTest is Test {
    CrowdFunding crowdFunding;

    address CREATOR = address(1);
    address USER1 = address(2);
    address USER2 = address(3);

    uint256 constant GOAL = 5 ether;
    uint256 constant DURATION = 3 days;

    function setUp() public {
        vm.prank(CREATOR);
        crowdFunding = new CrowdFunding(GOAL, DURATION);
    }

    function testContributeIncreasesBalance() public {
        vm.prank(USER1);
        crowdFunding.contribute{value: 1 ether}();

        assertEq(crowdFunding.contributions(USER1), 1 ether);
        assertEq(crowdFunding.raisedAmount(), 1 ether);
    }

    function testRefundWorksIfGoalNotMet() public {
        // contribute but not enough to meet goal
        vm.prank(USER1);
        crowdFunding.contribute{value: 1 ether}();

        // fast forward past deadline
        vm.warp(block.timestamp + DURATION + 1);

        uint256 beforeBal = USER1.balance;
        vm.prank(USER1);
        crowdFunding.refund();
        uint256 afterBal = USER1.balance;

        assertGt(afterBal, beforeBal); // got refunded
    }

    function testWithdrawWorksIfGoalMet() public {
        // 2 users contribute total > goal
        vm.deal(USER1, 10 ether);
        vm.deal(USER2, 10 ether);

        vm.prank(USER1);
        crowdFunding.contribute{value: 3 ether}();
        vm.prank(USER2);
        crowdFunding.contribute{value: 3 ether}();

        // fast forward
        vm.warp(block.timestamp + DURATION + 1);

        uint256 beforeBal = CREATOR.balance;
        vm.prank(CREATOR);
        crowdFunding.withdraw();
        uint256 afterBal = CREATOR.balance;

        assertGt(afterBal, beforeBal); // creator got funds
    }

    function testCantWithdrawTwice() public {
        vm.deal(USER1, 10 ether);
        vm.deal(USER2, 10 ether);

        vm.prank(USER1);
        crowdFunding.contribute{value: 3 ether}();
        vm.prank(USER2);
        crowdFunding.contribute{value: 3 ether}();

        vm.warp(block.timestamp + DURATION + 1);

        vm.startPrank(CREATOR);
        crowdFunding.withdraw();

        vm.expectRevert(CrowdFunding.ALREADY_WITHDRAWN.selector);
        crowdFunding.withdraw();
        vm.stopPrank();
    }
}
