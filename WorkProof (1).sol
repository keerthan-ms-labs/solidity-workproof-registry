// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.27;

/// @title workproof registry v0.3
/// @notice On-chain developer project registry with custom errors, modifiers, indexed events, and view/pure getters
contract WorkProof {
    /// @notice Thrown when title or proofUrl is given empty
    error EmptyInput();

    /// @notice Thrown when a targeted projectID does not exist
    /// @param _requiredID The required project ID for verification
    /// @param _maxID The maximum number of projects present for verification
    error InvalidProjectID(uint256 _requiredID, uint256 _maxID);

    /// @notice Thrown when the admin function is accessed by a non-admin
    error Unauthorized();

    /// @notice Thrown when the project is already verified
    /// @param _projectId The ID of the project that is already verified
    error AlreadyVerified(uint256 _projectId);

    /// @notice Emitted when a project is submitted by a developer
    event ProjectSubmitted(
        uint256 indexed projectID,
        address indexed developer,
        string title,
        uint64 timestamp
    );

    /// @notice Emitted when the admin verifies a project
    event ProjectVerified(
        uint256 indexed projectID,
        address indexed verified
    );

    struct Project {
        string title;
        string proofUrl;
        address wallet;
        uint64 timestamp;
        bool isVerified;
    }

    address public admin;
    uint256 public totalprojects;
    mapping(uint256 => Project) public projects;

    modifier onlyAdmin() {
        if (msg.sender != admin) revert Unauthorized();
        _;
    }

    modifier validProject(uint256 _projectId) {
        if (_projectId == 0 || _projectId > totalprojects) {
            revert InvalidProjectID(_projectId, totalprojects);
        }
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    /// @notice Submit a new project to the registry
    function submitProject(
        string calldata _title,
        string calldata _proofUrl
    ) external {
        if (isEmptyString(_title) || isEmptyString(_proofUrl)) {
            revert EmptyInput();
        }

        totalprojects += 1;
        uint256 newId = totalprojects;
        uint64 currentTime = uint64(block.timestamp);

        projects[newId] = Project({
            title: _title,
            proofUrl: _proofUrl,
            wallet: msg.sender,
            timestamp: currentTime,
            isVerified: false
        });

        emit ProjectSubmitted(newId, msg.sender, _title, currentTime);
    }

    /// @notice Mark an existing project as verified (Admin only)
    function verifyProject(uint256 _projectId)
        external
        onlyAdmin
        validProject(_projectId)
    {
        Project storage proj = projects[_projectId];
        if (proj.isVerified) revert AlreadyVerified(_projectId);

        proj.isVerified = true;

        emit ProjectVerified(_projectId, msg.sender);
    }

    /// @notice Returns the entire detail of a project for a given ID
    function getProject(uint256 _projectId)
        external
        view
        validProject(_projectId)
        returns (Project memory)
    {
        return projects[_projectId];
    }

    /// @notice Checks whether a project is verified
    function isProjectVerified(uint256 _projectId)
        external
        view
        validProject(_projectId)
        returns (bool)
    {
        return projects[_projectId].isVerified;
    }

    /// @notice Pure helper to check if a calldata string has zero byte length
    function isEmptyString(string calldata _str) public pure returns (bool) {
        return bytes(_str).length == 0;
    }
}