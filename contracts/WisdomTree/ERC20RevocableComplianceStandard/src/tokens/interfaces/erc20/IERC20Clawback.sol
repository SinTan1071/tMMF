// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 token clawback functions
 */
interface IERC20Clawback {
    /**
     * @notice Clawback method which provides an allowance for an authorized
     * @notice party to move tokens between any accounts
     * @param from Address from which tokens will be removed
     * @param to The recipient address
     * @param tokens Value which will be transferred
     */
    function clawback(
        address from,
        address to,
        uint256 tokens
    ) external;
}
