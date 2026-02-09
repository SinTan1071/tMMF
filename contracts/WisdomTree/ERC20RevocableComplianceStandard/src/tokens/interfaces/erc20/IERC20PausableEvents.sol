// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 pausable token events
 */
interface IERC20PausableEvents {
    /**
     * @notice Emit when transactions are stopped
     */
    event Pause();

    /**
     * @notice Emit when transactions are unpaused
     */
    event Unpause();
}
