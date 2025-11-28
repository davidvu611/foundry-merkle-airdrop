// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
// import {console} from "forge-std/console.sol";
import {console2} from "forge-std/console2.sol";

contract Test is Script {
    function run() public pure {
        uint[] memory arr = new uint[](1);
        arr[0] = 5;
        uint[1] memory data = [uint(5)];

        // why abi.encode will return different data?

        // 0x0000000000000000000000000000000000000000000000000000000000000005
          console2.logBytes(abi.encode(data));
        // 0x000000000000000000000000000000000000000000000000000000000000002000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000005
        console2.logBytes(abi.encode(arr));
    }
}
