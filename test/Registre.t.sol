// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Registre} from "../src/Registre.sol";

contract RegistreTest is Test {
    Registre internal reg;
    address internal scribe = address(0xB0B);
    address internal stranger = address(0xCAFE);

    bytes32 internal constant F1 = keccak256("reveil 1");
    bytes32 internal constant F2 = keccak256("reveil 2");

    event Recorded(uint32 indexed n, uint64 time, bytes32 fingerprint, bytes32 link);

    function setUp() public {
        reg = new Registre(scribe);
    }

    function testZeroScribeReverts() public {
        vm.expectRevert(Registre.ZeroScribe.selector);
        new Registre(address(0));
    }

    function testRecordAndChain() public {
        vm.warp(1_700_000_000);
        vm.expectEmit(true, false, false, true, address(reg));
        bytes32 link1 = keccak256(abi.encode(bytes32(0), F1, uint32(1)));
        emit Recorded(1, 1_700_000_000, F1, link1);
        vm.prank(scribe);
        uint32 n = reg.record(F1);
        assertEq(n, 1);
        assertEq(reg.count(), 1);

        (uint64 t, bytes32 fp, bytes32 link) = reg.entries(1);
        assertEq(t, 1_700_000_000);
        assertEq(fp, F1);
        assertEq(link, link1);

        vm.warp(1_700_003_600);
        vm.prank(scribe);
        uint32 n2 = reg.record(F2);
        assertEq(n2, 2);
        bytes32 link2 = keccak256(abi.encode(link1, F2, uint32(2)));
        (uint64 t2, bytes32 fp2, bytes32 lk2) = reg.entries(2);
        assertEq(t2, 1_700_003_600);
        assertEq(fp2, F2);
        assertEq(lk2, link2);
        assertEq(reg.count(), 2);
    }

    function testOnlyScribe() public {
        vm.prank(stranger);
        vm.expectRevert(abi.encodeWithSelector(Registre.NotScribe.selector, stranger));
        reg.record(F1);
        assertEq(reg.count(), 0);
    }

    function testZeroFingerprintReverts() public {
        vm.prank(scribe);
        vm.expectRevert(Registre.ZeroFingerprint.selector);
        reg.record(bytes32(0));
    }

    function testVerify() public {
        assertFalse(reg.verify(0, F1));
        assertFalse(reg.verify(1, F1));
        vm.prank(scribe);
        reg.record(F1);
        assertTrue(reg.verify(1, F1));
        assertFalse(reg.verify(1, F2));
        assertFalse(reg.verify(2, F1));
    }
}
