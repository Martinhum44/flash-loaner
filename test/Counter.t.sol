// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {FlashLoaner} from "../src/flashloaner.sol";
import {FlashLoaned} from "../src/loanreciever.sol";
import {MyToken} from "./mox/shitcoin.sol";

contract CounterTest is Test {
    FlashLoaner public loaner;
    FlashLoaned public loaned;
    MyToken public token;

    address owner = makeAddr("owner");
    address user = makeAddr("user");

    function setUp() public {
        vm.prank(owner);
        loaner = new FlashLoaner();
        vm.prank(user);
        loaned = new FlashLoaned(address(loaner));
        token = new MyToken(address(loaner));
        vm.deal(address(token.pool1()), 1.1 ether);
    }

    function testBorrowingFailedWithTooMuchDemand() public {
        vm.prank(user);
        vm.expectRevert(abi.encodeWithSelector(FlashLoaner.FlashLoaner__NotEnoughLiquidity.selector));
        loaned.borrow(address(token), 101 ether);
    }

    function testBorrowingSucceeded() public {
        vm.prank(user);
        loaned.borrow(address(token), 100 ether);
    }
}
