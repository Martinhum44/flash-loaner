// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Import the standard ERC20 implementation
import "lib/openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {Pool1} from "./pool1.sol";
import {Pool2} from "./pool2.sol";

contract MyToken is ERC20 {
    Pool1 public pool1;
    Pool2 public pool2;

    constructor(address loaner) ERC20("Shitcoin", "SHIT") {
        pool1 = new Pool1(address(this));
        pool2 = new Pool2(address(this));
        _mint(address(pool2), 110 ether);
        _mint(loaner, 100 ether);
    }
}