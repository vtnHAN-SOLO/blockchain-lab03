// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./FundingRecipient.sol";

contract CrowdFund {
    /////////////////
    /// Errors //////
    /////////////////

    error NotOpenToWithdraw();
    error WithdrawTransferFailed(address to, uint256 amount);
    error TooEarly(uint256 deadline, uint256 currentTimestamp);
    error AlreadyCompleted();

    //////////////////////
    /// State Variables //
    //////////////////////

    FundingRecipient public fundingRecipient;
    // Số ETH mỗi địa chỉ đã góp (dùng để hoàn tiền nếu thất bại)
    mapping(address => uint256) public balances;
    // true khi gọi vốn thất bại sau deadline → cho phép rút tiền
    bool public openToWithdraw;
    // Hạn chót gọi vốn: 2 giờ sau khi deploy
    uint256 public deadline = block.timestamp + 2 hours;
    // Ngưỡng cần đạt để coi là gọi vốn thành công
    uint256 public constant threshold = 1 ether;

    ////////////////
    /// Events /////
    ////////////////

    // Phát ra mỗi lần có người góp tiền (người góp, số tiền)
    event Contribution(address, uint256);

    ///////////////////
    /// Modifiers /////
    ///////////////////

    // Chặn mọi thao tác khi FundingRecipient đã nhận tiền (tránh kẹt ETH)
    modifier notCompleted() {
        if (fundingRecipient.completed()) revert AlreadyCompleted();
        _;
    }

    ///////////////////
    /// Constructor ///
    ///////////////////

    // Lưu địa chỉ contract nhận tiền khi gọi vốn thành công
    constructor(address fundingRecipientAddress) {
        fundingRecipient = FundingRecipient(fundingRecipientAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    // Góp ETH: cộng vào balances của người gửi và emit Contribution
    function contribute() public payable notCompleted {
        balances[msg.sender] += msg.value;
        emit Contribution(msg.sender, msg.value);
    }

    // Rút lại toàn bộ tiền đã góp khi gọi vốn thất bại (checks-effects-interactions)
    function withdraw() public notCompleted {
        if (!openToWithdraw) revert NotOpenToWithdraw();
        uint256 balance = balances[msg.sender];
        balances[msg.sender] = 0;
        (bool success, ) = msg.sender.call{ value: balance }("");
        if (!success) revert WithdrawTransferFailed(msg.sender, balance);
    }

    // Sau deadline: đủ threshold thì chuyển hết cho FundingRecipient, không thì mở rút tiền
    function execute() public notCompleted {
        if (block.timestamp <= deadline) revert TooEarly(deadline, block.timestamp);
        if (address(this).balance >= threshold) {
            fundingRecipient.complete{ value: address(this).balance }();
        } else {
            openToWithdraw = true;
        }
    }

    // Nhận ETH gửi thẳng vào contract → xử lý như contribute()
    receive() external payable {
        contribute();
    }

    ////////////////////////
    /// View Functions /////
    ////////////////////////

    // Số giây còn lại đến deadline (0 nếu đã hết hạn)
    function timeLeft() public view returns (uint256) {
        return deadline > block.timestamp ? deadline - block.timestamp : 0;
    }
}
