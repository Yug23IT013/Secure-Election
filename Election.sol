// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SecureElection {
    address public admin;
    bool public electionActive;

    struct Voter {
        bool isRegistered;
        bool hasVoted;
    }

    struct Candidate {
        string name;
        uint voteCount;
        bool isRegistered;
    }

    mapping(address => Voter) public voters;
    mapping(uint => Candidate) public candidates;
    uint public candidateCount;
    uint public voterCount;

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }

    modifier electionOngoing() {
        require(electionActive, "Election is not active");
        _;
    }

    constructor() {
        admin = msg.sender;
        electionActive = false;
    }

    function registerVoter(address _voter) public onlyAdmin {
        require(!voters[_voter].isRegistered, "Voter already registered");
        voters[_voter] = Voter(true, false);
        voterCount++;
    }

    function registerCandidate(string memory _name) public onlyAdmin {
        candidateCount++;
        candidates[candidateCount] = Candidate(_name, 0, true);
    }

    function startElection() public onlyAdmin {
        require(!electionActive, "Election already started");
        electionActive = true;
    }

    function endElection() public onlyAdmin {
        require(electionActive, "Election not active");
        electionActive = false;
    }

    function vote(uint _candidateId) public electionOngoing {
        require(voters[msg.sender].isRegistered, "Not a registered voter");
        require(!voters[msg.sender].hasVoted, "Already voted");
        require(candidates[_candidateId].isRegistered, "Candidate not registered");
        voters[msg.sender].hasVoted = true;
        candidates[_candidateId].voteCount++;
    }

    function getResults(uint _candidateId) public view returns (string memory name, uint votes) {
        require(!electionActive, "Election still active");
        Candidate memory c = candidates[_candidateId];
        return (c.name, c.voteCount);
    }
}
