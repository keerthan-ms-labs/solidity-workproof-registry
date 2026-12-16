//SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.20;
///@title Workproof registrey v0.2
///@notice Stores structured, data of the developers and verify the project 
contract workproof{
    struct Project{
        string title;
        string proofUrl;
        uint64 timestrap;
        address wallet;
        bool isVerified;

    }
    address public admin;
    uint256 public totalprojects;
    mapping(uint256 => Project) public Projects;
    constructor()
    {
        admin=msg.sender;
    }
    ///@param _title Name of the project 
    ///@param _proofUrl link of the git hub repo 
    function submitproject(
        string calldata _title , string calldata _proofUrl)
        external {
            totalprojects+=1;
            Projects[totalprojects]= Project({
                title: _title,
                proofUrl: _proofUrl,
                timestrap: uint64(block.timestamp),
                wallet: msg.sender,
                isVerified: false
            });
        }
        ///@notice allows the programmer to verify the projects
        ///@param _projectID the id for verifying the projects
        function verifyProject (uint256 _projectID) external{
            require(msg.sender == admin , "Only admins can verify");
            require(_projectID >0 && _projectID <=totalprojects, "Invalid project ID");

        
        Project storage proj= Projects[_projectID];
        proj.isVerified=true;
        }
}
        
 
        
    



    

    
