// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {Test} from "forge-std/Test.sol";
import {BaliseCommons} from "../src/BaliseCommons.sol";

contract MockBalise {
    mapping(address => uint256) public balanceOf;
    function set(address a, uint256 n) external { balanceOf[a] = n; }
}

contract BaliseCommonsTest is Test {
    MockBalise t; BaliseCommons c;
    address operator = address(this);
    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        t = new MockBalise();
        c = new BaliseCommons(address(t));
    }

    function testPublishSelfAttributes() public {
        vm.prank(alice);
        uint256 id = c.publish(bytes32(uint256(7)), "https://example.test/evidence");
        (address publisher, address author, , , , , , ) = c.contributions(id);
        assertEq(publisher, alice);
        assertEq(author, alice);
    }

    function testPublishForDeclaredAuthor() public {
        vm.prank(alice);
        uint256 id = c.publishFor(bob, bytes32(uint256(9)), "https://example.test/bob-work");
        (address publisher, address author, , , , , , ) = c.contributions(id);
        assertEq(publisher, alice);
        assertEq(author, bob);
    }

    function testPublishForRejectsZeroAuthor() public {
        vm.expectRevert(BaliseCommons.ZeroAuthor.selector);
        c.publishFor(address(0), bytes32(uint256(1)), "x");
    }

    function testAcceptOnlyOperator() public {
        uint256 id = c.publish(bytes32(uint256(7)), "x");
        c.accept(id); // operator == address(this)
        ( , , , , , , bool accepted, uint64 at) = c.contributions(id);
        assertTrue(accepted);
        assertEq(at, uint64(block.timestamp));
        vm.prank(alice);
        vm.expectRevert(BaliseCommons.NotOperator.selector);
        c.accept(id);
    }

    function testAcceptUnknownReverts() public {
        vm.expectRevert(BaliseCommons.UnknownContribution.selector);
        c.accept(0);
        vm.expectRevert(BaliseCommons.UnknownContribution.selector);
        c.accept(1);
    }

    function testAcceptIdempotent() public {
        uint256 id = c.publish(bytes32(uint256(7)), "x");
        c.accept(id);
        c.accept(id);
        ( , , , , , , bool accepted, ) = c.contributions(id);
        assertTrue(accepted);
    }

    function testPublishAndEndorse() public {
        uint256 id = c.publish(bytes32(uint256(7)), "https://example.test/evidence");
        t.set(alice, 42); vm.prank(alice); c.endorse(id);
        ( , , , , , uint256 n, , ) = c.contributions(id); assertEq(n, 42);
    }

    function testCannotEndorseTwice() public {
        uint256 id = c.publish(bytes32(uint256(7)), "x"); t.set(alice, 1);
        vm.startPrank(alice); c.endorse(id);
        vm.expectRevert(BaliseCommons.AlreadyEndorsed.selector); c.endorse(id); vm.stopPrank();
    }

    function testZeroHolderCannotEndorse() public {
        uint256 id = c.publish(bytes32(uint256(7)), "x");
        vm.expectRevert(BaliseCommons.NoVotingWeight.selector); c.endorse(id);
    }

    function testRejectEmpty() public {
        vm.expectRevert(BaliseCommons.EmptyEvidence.selector); c.publish(bytes32(0), "x");
        vm.expectRevert(BaliseCommons.EmptyUri.selector); c.publish(bytes32(uint256(1)), "");
    }

    function testRejectZeroToken() public {
        vm.expectRevert(BaliseCommons.ZeroToken.selector);
        new BaliseCommons(address(0));
    }
}
