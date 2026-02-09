// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 freeze token events
 */
interface IERC20FreezeEvents {
    /**
     * @notice Emit when account can't send transactions
     */
    event Freeze(address indexed account);

    /**
     * @notice Emit when account can't send transactinos
     */
    event Unfreeze(address indexed account);
}
