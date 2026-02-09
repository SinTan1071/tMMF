// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title IERC20WithRoles
 * @dev Interface of the ERC-20 role-based access control function for initialization.
 */
interface IERC20WithRoles {

    /**
     * @notice Initializes the contract with the given roles and token parameters.
     * @dev This function can only be called once, and should be called by a contract deployer or administrator.
     * @param name_ The name of the token.
     * @param symbol_ The symbol of the token.
     * @param decimals_ The number of decimals the token uses.
     * @param totalSupply_ The total supply of the token to be minted during initialization.
     * @param tokensRecipient_ The address that will receive the initial supply of tokens.
     * @param owner The address to be granted the `DEFAULT_ADMIN_ROLE`, which typically has the highest level of control.
     * @param issuer The address to be granted the `ISSUER_ROLE`, which is allowed to issue/mint new tokens.
     * @param registrar The address to be granted the `REGISTRAR_ROLE`, which is allowed to manage role assignments.
     */
    function initializeWithRoles(
        string memory name_,
        string memory symbol_,
        uint8 decimals_,
        uint256 totalSupply_,
        address tokensRecipient_,
        address owner,
        address issuer,
        address registrar
    ) external;
}