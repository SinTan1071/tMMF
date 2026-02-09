// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 token mint functions
 */
interface IERC20Mintable {
    /**
     * @notice Emit when tokens are minted (issued)
     */
    event Mint(address indexed to, uint256 amount);

    /**
     * @notice Function to mint (issue) tokens
     * @param to The address that will receive the minted tokens
     * @param tokens The amount of tokens to mint
     */
    function mint(address to, uint256 tokens) external;
}
