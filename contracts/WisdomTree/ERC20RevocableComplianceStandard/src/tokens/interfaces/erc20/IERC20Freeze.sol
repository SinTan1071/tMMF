// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 token freeze functions
 */
interface IERC20Freeze {
    /**
     * @notice Freeze the account balance
     * @param account Account to freeze
     */
    function freeze(address account) external;

    /**
     * @notice Unfreeze the account balance
     * @param account Account to unfreeze
     */
    function unfreeze(address account) external;

    /**
     * @return Bool flag - true if account is frozen
     * @param account Account to check for freeze
     */
    function isFrozen(address account) external view returns (bool);
}
