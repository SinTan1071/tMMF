// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 token burnable functions
 */
interface IERC20Burnable {
    /**
     * @notice Burns a specific amount of tokens for selected address
     * @notice Protected by permission module
     * @param from Address from which tokens were burned
     * @param value The amount of token to be burned
     */
    function burn(address from, uint256 value) external;
}
