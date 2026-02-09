// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @dev Batch freeze ERC20 interface
 */
interface IERC20BatchFreeze {
    /**
     *  @dev function allowing to set frozen addresses as frozen in batch
     *  IMPORTANT : THIS TRANSACTION COULD EXCEED GAS LIMIT IF `_userAddresses.length` IS TOO HIGH,
     *  USE WITH CARE OR YOU COULD LOSE TX FEES WITH AN "OUT OF GAS" TRANSACTION
     *  @param _userAddresses The addresses for which to update frozen status
     *  This function can only be called by a wallet set as agent of the token
     *  emits _userAddresses.length `Freeze` events
     */
    function batchFreeze(address[] calldata _userAddresses) external;

    /**
     *  @dev function allowing to unfreeze frozen addresses in batch
     *  IMPORTANT : THIS TRANSACTION COULD EXCEED GAS LIMIT IF `_userAddresses.length` IS TOO HIGH,
     *  USE WITH CARE OR YOU COULD LOSE TX FEES WITH AN "OUT OF GAS" TRANSACTION
     *  @param _userAddresses The addresses for which to update frozen status
     *  This function can only be called by a wallet set as agent of the token
     *  emits _userAddresses.length `Unfreeze` events
     */
    function batchUnfreeze(address[] calldata _userAddresses) external;
}
