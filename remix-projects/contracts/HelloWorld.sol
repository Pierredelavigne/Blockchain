// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract HelloWorld {
    string public message = "Hello Ethereum";

    function setMessage(string memory _message) public {
        message = _message;
    }
}