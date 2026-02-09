// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 clawback token events
 */
interface IERC20ClawbackEvents {
    /**
     * @notice Emit when a clawback happened
     */
    event Clawback(address indexed from, address indexed to, uint256 tokens);
}
