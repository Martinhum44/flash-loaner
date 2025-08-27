// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

interface ILoanReciever {
    function executeFlashLoan(address token, uint amount) external;
}

interface IERC20 {
    function transferFrom(address from, address to, uint amount) external;
    function transfer(address to, uint amount) external;
    function balanceOf(address addr) external view returns(uint);
}

contract FlashLoaner {
    error FlashLoaner__LoanNotRepayed(uint balance, uint expected);
    error FlashLoaner__SenderNotOwner();
    error FlashLoaner__NotEnoughFees();
    error FlashLoaner__NotEnoughLiquidity();
    error FlashLoaner__Reentrancy();

    uint constant FEE_PERCENT = 5;
    uint private reentrancy_lock = 0;
    address owner;

    mapping(address token => uint amountRecolectedWithFees) amountRecolectedWithFees;

    constructor(){ owner = msg.sender; }

    modifier reentrancyGuard {
        if(reentrancy_lock == 1) revert FlashLoaner__Reentrancy();
        reentrancy_lock = 1;
        _;
        reentrancy_lock = 0;
    }
    
    modifier onlyOwner {
        if(msg.sender != owner) revert FlashLoaner__SenderNotOwner();
        _;
    }

    function borrowToken(address token, uint amount) public reentrancyGuard {
        if(IERC20(token).balanceOf(address(this)) < amount) revert FlashLoaner__NotEnoughLiquidity();
        uint fee = (amount*FEE_PERCENT)/100;
        uint initial_balance = IERC20(token).balanceOf(address(this));
        IERC20(token).transfer(msg.sender, amount);
        ILoanReciever(msg.sender).executeFlashLoan(token, amount);
        IERC20(token).transferFrom(msg.sender, address(this), amount + fee);
        if(IERC20(token).balanceOf(address(this)) != initial_balance + fee) revert FlashLoaner__LoanNotRepayed(IERC20(token).balanceOf(address(this)), initial_balance + fee);
        amountRecolectedWithFees[token] += fee;
    }

    function borrowTokenAndExpectHighBalance(address token, uint amount) external reentrancyGuard {
        borrowToken(token, amount);
    }

    function withdrawToken(address token, uint amount) external onlyOwner {
        if(amountRecolectedWithFees[token] < amount) revert FlashLoaner__NotEnoughFees();
        IERC20(token).transfer(token, amount);
    }
}
