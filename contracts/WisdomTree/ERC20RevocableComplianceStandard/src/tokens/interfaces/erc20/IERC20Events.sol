// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title IERC20Events
 * @dev Interface for ERC20 Events
 */
interface IERC20Events {
    /**
     * @notice Write info to the log about tokens transfer
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @notice Write info to the log about approval
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
