// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title ERC-20 token compliance revocable package interface
 */
interface IERC20RevocableCompliance {
    event ComplianceAdded(address indexed _context);
    event ComplianceRemoved(address indexed _context);

    /**
     * @notice Add compliance context to token
     * @param context address of the Context to be added
     */
    function setCompliance(address context) external;

    /**
     * @notice Remove compliance context from token
     */
    function removeCompliance() external;

    /**
     * @notice Verify that an address is whitelisted. If no whitelist is set, the check is skipped.
     * @param from The address from which the tokens will be sent
     * @param to The address to which the tokens will be sent
     * @param amount The amount of tokens to be transferred
     * @return bool True if the transfer is compliant, false otherwise.
     */
    function isAddressWhitelisted(address from, address to, uint256 amount) external view returns (bool);

    /**
     * @notice Returns the compliance context from token
     */
    function getCompliance() external view returns (address);
}