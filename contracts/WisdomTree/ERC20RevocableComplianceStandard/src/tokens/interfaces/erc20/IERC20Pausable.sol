// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 token pausable methods
 */
interface IERC20Pausable {
    /**
     * @notice Called by the registrar to pause, triggers stopped state
     */
    function pause() external;

    /**
     * @dev Called by the registrar to unpause, returns to normal state
     */
    function unpause() external;

    /**
     * @notice Show whether a token is paused or not
     */
    function isPaused() external view returns (bool);
}
