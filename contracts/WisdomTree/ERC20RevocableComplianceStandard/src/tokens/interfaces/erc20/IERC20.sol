// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

/**
 * @title Interface of the ERC-20 token functions
 */
interface IERC20 {
    /**
     * @notice ERC-20 transfer function
     * @param to The address receiving the transfer
     * @param tokens the amount of tokens to be transferred
     * @return bool flag - true if transfer is successful
     */
    function transfer(address to, uint256 tokens) external returns (bool);

    /**
     * @dev Approve the passed address to spend the specified amount of tokens on behalf of msg.sender.
     * @dev Beware that changing an allowance with this method brings the risk that someone may use both the old
     * @dev and the new allowance by unfortunate transaction ordering. One possible solution to mitigate this
     * @dev race condition is to first reduce the spender's allowance to 0 and set the desired value afterwards:
     * @dev https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     * @param spender The address which will spend the funds.
     * @param tokens The amount of tokens to be spent.
     * @return success approve result.
     */
    function approve(address spender, uint256 tokens) external returns (bool success);

    /**
     * @notice ERC-20 transferFrom function.
     * @param to The address to receive the transfer
     * @param tokens the amount of tokens to be transferred
     * @param from The address sending the transfer
     * @return bool flag - true if transfer is successfule
     */
    function transferFrom(
        address from,
        address to,
        uint256 tokens
    ) external returns (bool);

    /**
     * @return the name of the token.
     */
    function name() external view returns (string memory);

    /**
     * @return the symbol of the token, usually a shorter version of the
     * name.
     */
    function symbol() external view returns (string memory);

    /**
     * @return the number of decimals used to get its user representation.
     * For example, if `decimals` equals `2`, a balance of `505` tokens should
     * be displayed to a user as `5,05` (`505 / 10 ** 2`).
     *
     * Tokens usually opt for a value of 18, imitating the relationship between
     * Ether and Wei. This is the value {ERC20} uses, unless {_setupDecimals} is
     * called.
     *
     * NOTE: This information is only used for _display_ purposes: it in
     * no way affects any of the arithmetic of the contract, including
     * {IERC20-balanceOf} and {IERC20-transfer}.
     */
    function decimals() external view returns (uint8);

    /**
     * @return Total number of tokens in existence
     */
    function totalSupply() external view returns (uint256);

    /**
     * @param tokenHolder Token holder address
     * @return result Token holder balance
     */
    function balanceOf(address tokenHolder) external view returns (uint256 result);

    /**
     * @dev Function to check the amount of tokens that an owner allowed to a spender.
     * @param tokenOwner address The address which owns the funds.
     * @param spender address The address which will spend the funds.
     * @return tokens A uint256 specifying the amount of tokens still available for the spender.
     */
    function allowance(address tokenOwner, address spender) external view returns (uint256 tokens);
}
