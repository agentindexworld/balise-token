// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Balise} from "../src/Balise.sol";

contract BaliseTest is Test {
    Balise internal token;
    address internal holder = address(0xBEEF);

    function setUp() public {
        token = new Balise(holder);
    }

    function testMetadata() public view {
        assertEq(token.name(), "Balise");
        assertEq(token.symbol(), "BALISE");
        assertEq(token.decimals(), 18);
    }

    function testSupply() public view {
        assertEq(token.totalSupply(), 1_000_000e18);
        assertEq(token.balanceOf(holder), 1_000_000e18);
    }

    function testTransfer() public {
        vm.prank(holder);
        token.transfer(address(0xCAFE), 42e18);
        assertEq(token.balanceOf(address(0xCAFE)), 42e18);
    }

    function testZeroHolderReverts() public {
        vm.expectRevert(bytes("holder is zero address"));
        new Balise(address(0));
    }
}
