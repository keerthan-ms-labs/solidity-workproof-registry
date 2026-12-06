// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.20;
///@title Workproof Registry v0.1
///@notice Tracks the completed verified projects per develop address 
contract workproof{
    address public admin;
    mapping(address => uint256) public projectCount;
    constructor()
    {
        admin=msg.sender;
    }
    ///@notice Increments the caller's completed projects count by 1
    function logProject() public {
        projectCount[msg.sender] +=1;
    }
}