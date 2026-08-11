//run as    forge test --match-path test/FFI.t.sol -vvvv --ffi
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";

contract FFI is Test {
    function testFFI() public {
        // Prepare the command and arguments for the FFI call
        string[] memory inputs = new string[](2);
        // inputs[0] = "echo";
        inputs[0] = "cat";
        inputs[1] = "src/TextFiles/FFItext.txt";

        // Call the FFI function to connect with external file
        bytes memory result = vm.ffi(inputs);

        // Convert the result to a string and log it
        string memory output = string(result);
        console.log("FFI Output:", output);
    }
}
