// SPDX-License-Identifier: MIT
pragma solidity 0.8.37;
interface IBaseIdentityHub {
    function registerProfile(string calldata handle) external payable;
    function issueAttestation(address subject, bytes32 schemaHash) external returns (uint256);
    function cancelAttestation(uint256 attestationId) external;
}
