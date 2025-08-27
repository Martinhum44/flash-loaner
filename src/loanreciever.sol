// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Pool1} from "test/mox/pool1.sol";
import {Pool2} from "test/mox/pool2.sol";

interface ILoanReciever {
    function executeFlashLoan(address token, uint amount) external;
}

interface ILoaner {
    function borrowToken(address token, uint amount) external;
}

interface IERC20 {
    function transferFrom(address from, address to, uint amount) external;
    function transfer(address to, uint amount) external;
    function balanceOf(address addr) external view returns(uint);
    function approve(address spender, uint amount) external;
}

interface IThisToken is IERC20 {
    function pool1() external view returns(Pool1);
    function pool2() external view returns(Pool2);
}

contract FlashLoaned is ILoanReciever {
    error FlashLoaner__LoanNotRepayed();
    error FlashLoaner__SenderNotLoaner();
    error FlashLoaner__SenderNotOwner();

    uint constant FEE_PERCENT = 5;

    address owner;
    ILoaner loaner;

    constructor(address _loaner) {
        owner = msg.sender;
        loaner = ILoaner(_loaner);
    }

    modifier onlyLoaner() {
        if(msg.sender != address(loaner)) revert FlashLoaner__SenderNotLoaner();
        _;
    }

    modifier onlyOwner() {
        if(msg.sender != owner) revert FlashLoaner__SenderNotLoaner();
        _;
    }

    function borrow(address token, uint amount) external onlyOwner{
        uint fee = (amount*FEE_PERCENT)/100;
        IERC20(token).approve(address(loaner), amount + fee);
        loaner.borrowToken(token, amount);
    }

    function executeFlashLoan(address token, uint amount) external onlyLoaner{
        IERC20(token).approve(address(IThisToken(token).pool1()), amount);
        Pool1(IThisToken(token).pool1()).sellToken(amount);
        Pool2(IThisToken(token).pool2()).buyToken{value: address(this).balance}();
    }

    function withdrawEarnings(address token) external onlyOwner {
        IERC20(token).transfer(msg.sender, IERC20(token).balanceOf(address(this)));
    }

    fallback() payable external {}

    receive() payable external {}
}
