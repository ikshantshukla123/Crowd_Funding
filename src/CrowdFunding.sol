// SPDX_License-Identifier: MIT

pragma solidity ^0.8.19;

contract CrowdFunding {

   enum State {
        ONGOING,
        SUCCESSFUL,
        FAILED
    }

    address public creator;
    uint256 public goal;
    uint256 public deadline;
    uint256 public raisedAmount;
    State private s_state;

    mapping(address => uint256) public contributions;

    bool public withdrawn;

   
    error GOAL_NOT_REACHED();
    error MUST_SEND_ETH();
    error ALREADY_WITHDRAWN();
    error GOAL_WAS_REACHED();

    event ContributionMade(address contributor, uint256 amount);
    event FundsWithdrawn(address creator, uint256 amount);
    event RefundClaimed(address contributor, uint256 amount);

    modifier onlyCreater() {
        require(msg.sender == creator, "only creater can call this function");
        _;
    }

    modifier beforeDeadline() {
        require(block.timestamp < deadline, "dealine has passed");
        _;
    }

    modifier afterDeadline() {
        require(block.timestamp >= deadline, "deadline is not passed");
        _;
    }

    constructor(uint256 _goal, uint256 _deadline) {
        creator = msg.sender;
        goal = _goal;
        deadline = block.timestamp + _deadline;
        s_state = State.ONGOING;
    }

    function contribute() public payable beforeDeadline {
        if (msg.value == 0) {
            revert MUST_SEND_ETH();
        }

        contributions[msg.sender] += msg.value;
        raisedAmount += msg.value;
        emit ContributionMade(msg.sender, msg.value);
    }

    function withdraw() external onlyCreater afterDeadline {
        if (raisedAmount < goal) {
            revert GOAL_NOT_REACHED();
        }
        if (withdrawn) {
            revert ALREADY_WITHDRAWN();
        }
        s_state = State.SUCCESSFUL;
        withdrawn = true;
        payable(creator).transfer(address(this).balance);
        emit FundsWithdrawn(creator, raisedAmount);
    }

     function refund() external afterDeadline {
     
        if(raisedAmount >= goal){
          revert GOAL_WAS_REACHED();
        }
        uint256 amount = contributions[msg.sender];
        require(amount > 0, "No contributions");
        s_state = State.FAILED;
        contributions[msg.sender] = 0;
        payable(msg.sender).transfer(amount);
        emit RefundClaimed(msg.sender, amount);
    }

     function getState() external view returns (State) {
        return s_state;
    }


}
