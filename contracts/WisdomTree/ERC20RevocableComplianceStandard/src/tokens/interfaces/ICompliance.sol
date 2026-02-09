// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Compliance interface for transfer validations
 * @dev Interface to define compliance rules for token transfers
 */
interface ICompliance {
    /**
     * @notice Determines if a transfer is allowed under compliance rules
     * @dev Checks if a transfer from one address to another with a specific amount is compliant
     * @dev Compliance rules can include, but are not limited to:
     * @dev - Checking if both sender and receiver are whitelisted
     * @dev - Ensuring the amount does not exceed certain limits
     * @dev - Verifying transfer does not violate the regulatory requirements set by the contract
     * @param from Address of the sender of the tokens
     * @param to Address of the receiver of the tokens
     * @param amount Amount of tokens to be transferred
     * @return bool Returns true if the transfer is compliant, false otherwise
     */
    function canTransfer(
        address from,
        address to,
        uint256 amount
    ) external view returns (bool);
}
