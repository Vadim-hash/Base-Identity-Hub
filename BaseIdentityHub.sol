// SPDX-License-Identifier: MIT
pragma solidity 0.8.37;

contract BaseIdentityHub {
    struct Attestation {
        address attester;
        address subject;
        bytes32 schemaHash;
        uint256 issuedAt;
        bool isValid;
    }

    address payable public immutable hubAdmin;
    string public hubDescriptor;
    uint256 public registrationFeeWei;
    uint256 public attestationCounter;
    uint256 public accumulatedFees;
    bool public isHubHalted;

    mapping(address => bool) public verifiedAttesters;
    mapping(address => string) public userHandles;
    mapping(uint256 => Attestation) public attestations;

    event AttesterAdded(address indexed attester);
    event AttestationCanceled(uint256 indexed attestationId);
    event TreasuryDeposited(address indexed funder, uint256 amount);
    event ReservesEmptied(address indexed admin, uint256 amount);
    event FeesGathered(address indexed admin, uint256 amount);
    event HubHaltToggled(bool isHalted);
    event AttestationIssued(uint256 indexed attestationId, address indexed attester, address indexed subject, bytes32 schemaHash);
    event ProfileRegistered(address indexed user, string handle);
    event AttesterRevoked(address indexed attester);
    event DescriptorUpdated(string newDescriptor);

    modifier onlyAdmin() {
        require(msg.sender == hubAdmin, "BaseID: Access denied");
        _;
    }

    modifier whenNotHalted() {
        require(!isHubHalted, "BaseID: Hub is halted");
        _;
    }

    constructor() {
        hubAdmin = payable(msg.sender);
        hubDescriptor = "Base Decentralized Identity Hub v1";
        registrationFeeWei = 10000000000000; // 0.00001 ETH
        isHubHalted = false;
        verifiedAttesters[msg.sender] = true;
    }

    // 1. addVerifiedAttester
    function addVerifiedAttester(address attester) external onlyAdmin {
        require(!verifiedAttesters[attester], "BaseID: Already verified");
        verifiedAttesters[attester] = true;
        emit AttesterAdded(attester);
    }

    // 2. cancelAttestation
    function cancelAttestation(uint256 attestationId) external {
        Attestation storage a = attestations[attestationId];
        require(attestationId > 0 && attestationId <= attestationCounter, "BaseID: Invalid ID");
        require(msg.sender == a.attester || msg.sender == hubAdmin, "BaseID: Unauthorized");
        require(a.isValid, "BaseID: Already revoked");

        a.isValid = false;
        emit AttestationCanceled(attestationId);
    }

    // 3. depositHubTreasury
    function depositHubTreasury() external payable whenNotHalted {
        require(msg.value > 0, "BaseID: Zero deposit");
        accumulatedFees += msg.value;
        emit TreasuryDeposited(msg.sender, msg.value);
    }

    // 4. emptyHubReserves
    function emptyHubReserves() external onlyAdmin {
        uint256 balance = address(this).balance;
        require(balance > 0, "BaseID: Zero balance");

        accumulatedFees = 0;
        (bool sent, ) = hubAdmin.call{value: balance}("");
        require(sent, "BaseID: Sweep failed");

        emit ReservesEmptied(hubAdmin, balance);
    }

    // 5. gatherPlatformFees
    function gatherPlatformFees() external onlyAdmin {
        uint256 amount = accumulatedFees;
        require(amount > 0, "BaseID: Zero fees");

        accumulatedFees = 0;
        (bool sent, ) = hubAdmin.call{value: amount}("");
        require(sent, "BaseID: Harvest failed");

        emit FeesGathered(hubAdmin, amount);
    }

    // 6. haltIdentityHub
    function haltIdentityHub(bool isHalted) external onlyAdmin {
        isHubHalted = isHalted;
        emit HubHaltToggled(isHalted);
    }

    // 7. issueAttestation
    function issueAttestation(address subject, bytes32 schemaHash) external whenNotHalted returns (uint256) {
        require(verifiedAttesters[msg.sender], "BaseID: Not a verified attester");
        require(subject != address(0), "BaseID: Zero address");

        attestationCounter++;
        attestations[attestationCounter] = Attestation({
            attester: msg.sender,
            subject: subject,
            schemaHash: schemaHash,
            issuedAt: block.timestamp,
            isValid: true
        });

        emit AttestationIssued(attestationCounter, msg.sender, subject, schemaHash);
        return attestationCounter;
    }

    // 8. registerProfile
    function registerProfile(string calldata handle) external payable whenNotHalted {
        require(bytes(handle).length > 0, "BaseID: Empty handle");
        require(msg.value >= registrationFeeWei, "BaseID: Insufficient fee");

        accumulatedFees += msg.value;
        userHandles[msg.sender] = handle;

        emit ProfileRegistered(msg.sender, handle);
    }

    // 9. revokeAttesterStatus
    function revokeAttesterStatus(address attester) external onlyAdmin {
        require(verifiedAttesters[attester], "BaseID: Not verified");
        require(attester != msg.sender, "BaseID: Cannot revoke self");
        verifiedAttesters[attester] = false;
        emit AttesterRevoked(attester);
    }

    // 10. updateHubDescriptor
    function updateHubDescriptor(string calldata newDescriptor) external onlyAdmin {
        require(bytes(newDescriptor).length > 0, "BaseID: Empty string");
        hubDescriptor = newDescriptor;
        emit DescriptorUpdated(newDescriptor);
    }
}
