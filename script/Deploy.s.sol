// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console} from "forge-std/Script.sol";
import {Balise} from "../src/Balise.sol";

contract Deploy is Script {
    function run() external returns (Balise token) {
        token = new Balise(msg.sender);
        console.log("Balise deployed at", address(token));
    }
}
