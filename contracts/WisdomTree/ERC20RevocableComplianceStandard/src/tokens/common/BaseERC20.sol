// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../interfaces/IERC165.sol";
import "../interfaces/erc20/IERC20Token.sol";
import "../../common/access-control/AccessControl.sol";
import "../../common/libraries/StorageSlot.sol";
import "../../tokens/interfaces/IBeacon.sol";

/**
 * @title BaseERC20
 * @dev Implementation of the basic standard ERC20 token with Access Control and upgradeability.
 */
contract BaseERC20 is 
    IERC165,
    IERC20,
    IERC20WithRoles,
    IERC20Burnable,
    IERC20Mintable,
    IERC20Events,
    AccessControl
{

    using StorageSlot for StorageSlot.AddressSlot;
    using StorageSlot for StorageSlot.Uint256Slot;
    using StorageSlot for StorageSlot.BooleanSlot;
    using StorageSlot for StorageSlot.Uint8Slot;
    using StorageSlot for StorageSlot.StringSlot;

    // Beacon Address
    bytes32 internal constant _BEACON_SLOT = keccak256("proxy.beacon");

    // Initialization owner address
    bytes32 internal constant _INIT_OWNER_SLOT = keccak256("proxy.initializationOwnerAddress");

    // Token total supply
    bytes32 internal constant _TOTAL_SUPPLY_SLOT = keccak256("proxy.totalSupply");

    // Contract initialization status
    bytes32 internal constant _IS_INITIALIZED_SLOT = keccak256("proxy.isInitialized");

    // Stores number of the token decimals
    bytes32 internal constant _DECIMALS_SLOT = keccak256("proxy.decimals");

    // Stores token name
    bytes32 internal constant _NAME_SLOT = keccak256("proxy.name");

    // Stores token symbol
    bytes32 internal constant _SYMBOL_SLOT = keccak256("proxy.symbol");

    // Stores token holders balances
    bytes32 internal constant _BALANCES_SLOT = keccak256("proxy.balances");

    // Token approvals
    bytes32 internal constant _ALLOWED_SLOT = keccak256("proxy.allowed");

    /**
     * @dev Emitted when the Beacon address is changed.
     * @param previousBeacon The address of the previous Beacon.
     * @param newBeacon The address of the new Beacon.
     */
    event BeaconChanged(address indexed previousBeacon, address indexed newBeacon);


    /**
     * @notice Inputs verification
     * @param addr The address to verify
     * @param value the amount of tokens to be verified
     */
    modifier verifyInputs(address addr, uint256 value) {
        require(addr != address(0x00), "verifyInputs: Invalid address");
        require(value > 0x00, "verifyInputs: Invalid value");
        _;
    }

    /**
     * @notice Ensure that only the initialization owner can call certain functions.
     */
    modifier onlyInitializationOwner() {
        require(msg.sender == StorageSlot.getAddressSlot(_INIT_OWNER_SLOT).value, "initialize: Caller is not the initialization owner");
        _;
    }

    /**
     * @notice Initialize the contract with the given initialization owner address and roles.
     * @param name_ The name of the token
     * @param symbol_ The symbol of the token
     * @param decimals_ The number of decimals of the token
     * @param totalSupply_ The total supply of the token
     * @param tokensRecipient_ The address receiving the initial supply of tokens
     * @param owner The address assigned the DEFAULT_ADMIN_ROLE
     * @param issuer The address assigned the ISSUER_ROLE
     * @param registrar The address assigned the REGISTRAR_ROLE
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
    ) external onlyInitializationOwner {
        require(owner != address(0), "initialize: Invalid address for owner");
        require(issuer != address(0), "initialize: Invalid address for issuer");
        require(registrar != address(0), "initialize: Invalid address for registrar");
        require(!StorageSlot.getBooleanSlot(_IS_INITIALIZED_SLOT).value, "initialize: contract already initialized");

        require(
            (bytes(symbol_).length > 0) && (bytes(symbol_).length < 13),
            "Symbol length should always be between 1 & 12"
        );
        require(decimals_ > 0 && decimals_ <= 18, "Invalid decimals_ value");
        require(bytes(name_).length > 0, "Empty name");

        // Set the values using storage slots
        StorageSlot.getStringSlot(_NAME_SLOT).value = name_;
        StorageSlot.getStringSlot(_SYMBOL_SLOT).value = symbol_;
        StorageSlot.getUint8Slot(_DECIMALS_SLOT).value = decimals_;

        if (totalSupply_ > 0) {
            require(tokensRecipient_ != address(0x00), "Can't mint tokens to the empty address");
            _mint(tokensRecipient_, totalSupply_);
        }

        _grantRole(DEFAULT_ADMIN_ROLE, owner);
        _grantRole(ISSUER_ROLE, issuer);
        _grantRole(REGISTRAR_ROLE, registrar);
        _setRoleAdmin(ISSUER_ROLE, DELEGATED_ADMIN_ROLE);
        _setRoleAdmin(REGISTRAR_ROLE, DELEGATED_ADMIN_ROLE);

        // Set the initialization flag using storage slot
        StorageSlot.getBooleanSlot(_IS_INITIALIZED_SLOT).value = true;

    }

    /**
     * @notice Allows the contract's DEFAULT_ADMIN_ROLE to upgrade the Beacon and optionally execute a function on the new implementation.
     * @param newBeacon The address of the new Beacon contract.
     * @param callData The data to be passed to the delegate call on the new implementation.
     *
     * Emits a {BeaconChanged} event.
     *
     * Requirements:
     * - The caller must have the `DEFAULT_ADMIN_ROLE`.
     * - `newBeacon` cannot be the zero address.
     */
    function upgradeBeaconToAndCall(
        address newBeacon,
        bytes memory callData
    ) 
        external 
        onlyRole(DEFAULT_ADMIN_ROLE) 
    {
        require(newBeacon != address(0), "Proxy: new beacon is the zero address");
        address previousBeacon = StorageSlot.getAddressSlot(_BEACON_SLOT).value;
        _setBeacon(newBeacon);
        emit BeaconChanged(previousBeacon, newBeacon);
        
        if (callData.length > 0) {
            address implementationAddress = IBeacon(StorageSlot.getAddressSlot(_BEACON_SLOT).value).implementation();
            (bool success, ) = implementationAddress.delegatecall(callData);
            require(success, "Proxy: Call failed");
        }
    }

    /**
     * @dev Internal function to set a new Beacon address in the contract's storage.
     * @param newBeacon The address of the new Beacon contract.
     *
     */
    function _setBeacon(address newBeacon) private {
        require(newBeacon != address(0), "Proxy: new beacon is the zero address");
        StorageSlot.getAddressSlot(_BEACON_SLOT).value = newBeacon;
    }
         
    /**
     * @dev Approve the passed address to spend the specified amount of tokens on behalf of msg.sender.
     * @dev Beware that changing an allowance with this method brings the risk that someone may use both the old
     * @dev and the new allowance by unfortunate transaction ordering. One possible solution to mitigate this
     * @dev race condition is to first reduce the spender's allowance to 0 and set the desired value afterwards:
     * @dev https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     * @param spender The address which will spend the funds.
     * @param tokens The amount of tokens to be spent.
     */
    function approve(address spender, uint256 tokens) external virtual override returns (bool) {
        require(spender != address(0x00), "approve: No spender");
        require(spender != msg.sender, "approve: Same spender");

        StorageSlot.getUint256Slot(keccak256(abi.encode(_ALLOWED_SLOT, msg.sender, spender))).value = tokens;

        emit Approval(msg.sender, spender, tokens);

        return true;
    }

    /**
     * @notice ERC-20-Lite transfer function.
     * @param to The address which you want to transfer to
     * @param value the amount of tokens to be transferred
     * @return bool flag - true if transfer is successful
     */
    function transfer(address to, uint256 value) external virtual override returns (bool) {
        require(to != address(0x00), "transfer: Invalid address");
        return _transfer(msg.sender, to, value);
    }

    /**
     * @notice ERC-20 transferFrom function.
     * @param to The address which you want to transfer to
     * @param tokens the amount of tokens to be transferred
     * @param from The address from which will be transferred token
     * @return bool flag - true if transfer is successfule
     */
    function transferFrom(
        address from,
        address to,
        uint256 tokens
    ) external virtual override returns (bool) {
        require(to != address(0x00), "transfer: Invalid address");
        return _transferFrom(from, to, tokens);
    }

    /**
     * @notice Function to mint tokens
     * @param to The address that will receive the minted tokens
     * @param value The amount of tokens to mint
     */
    function mint(address to, uint256 value) external virtual override onlyRole(REGISTRAR_ROLE) verifyInputs(to, value) {
        _mint(to, value);
    }

    /**
     * @notice Burns a specific amount of tokens for selected address
     * @notice Protected by permission module
     * @param from Address from which tokens were burned
     * @param value The amount of token to be burned
     */
    function burn(address from, uint256 value) external virtual override onlyRole(REGISTRAR_ROLE) verifyInputs(from, value) {
        _burn(from, value);
    }

    /**
     * @return the name of the token.
     */
    function name() external view override returns (string memory) {
        return StorageSlot.getStringSlot(_NAME_SLOT).value;
    }

    /**
     * @return the symbol of the token, usually a shorter version of the
     * name.
     */
    function symbol() external view override returns (string memory) {
        return StorageSlot.getStringSlot(_SYMBOL_SLOT).value;
    }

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
    function decimals() external view override returns (uint8) {
        return StorageSlot.getUint8Slot(_DECIMALS_SLOT).value;
    }

    /**
     * @return Total number of tokens in existence
     */
    function totalSupply() external view override returns (uint256) {
        return StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value;

    }

    /**
     * @param tokenHolder Token holder address
     * @return result Token holder balance
     */
    function balanceOf(address tokenHolder) external view override returns (uint256 result) {
        return StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, tokenHolder))).value;

    }

    /**
     * @dev Function to check the amount of tokens that an owner allowed to a spender.
     * @param owner address The address which owns the funds.
     * @param spender address The address which will spend the funds.
     * @return tokens A uint256 specifying the amount of tokens still available for the spender.
     */
    function allowance(address owner, address spender) external view override returns (uint256 tokens) {
        return StorageSlot.getUint256Slot(keccak256(abi.encode(_ALLOWED_SLOT, owner, spender))).value;
    }

    /**
     * @notice Update balances
     * @param from Sender address
     * @param to Recipient address
     * @param tokens the amount of tokens to be transferred
     */
    function _transferFrom(
        address from,
        address to,
        uint256 tokens
    ) internal returns (bool) {
        if (from != msg.sender) {
            uint256 allowedTokens = StorageSlot.getUint256Slot(keccak256(abi.encode(_ALLOWED_SLOT, from, msg.sender))).value;
            require(allowedTokens >= tokens, "_transferFrom: Transfer not allowed");

            unchecked {
                StorageSlot.getUint256Slot(keccak256(abi.encode(_ALLOWED_SLOT, from, msg.sender))).value = allowedTokens - tokens;
            }
        }

        return _transfer(from, to, tokens);
    }


    /**
     * @notice Transfer function.
     * @param from The address which you want to transfer from
     * @param to The address which you want to transfer to
     * @param value the amount of tokens to be transferred
     */
    function _transfer(
        address from,
        address to,
        uint256 value
    ) internal returns (bool) {
        require(from != to, "_transfer: Cannot transfer to yourself");

        uint256 fromBalance = StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, from))).value;
        require(fromBalance >= value, "_transfer: Insufficient funds");

        if (from == address(0)) {
            uint256 currentTotalSupply = StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value;
            require(type(uint256).max - value >= currentTotalSupply, "_transfer: totalSupply overflow");
            StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value = currentTotalSupply + value;
        } else {
            StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, from))).value = fromBalance - value;
        }

        if (to == address(0)) {
            uint256 currentTotalSupply = StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value;
            require(currentTotalSupply >= value, "_transfer: totalSupply underflow");
            StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value = currentTotalSupply - value;
        } else {
            uint256 toBalance = StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, to))).value;
            StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, to))).value = toBalance + value;
        }

        emit Transfer(from, to, value);

        return true;
    }


    /**
    * @notice Mints a specific amount of tokens.
    * @param to Address to which tokens to be minted
    * @param value The amount of tokens to be minted.
    */
    function _mint(address to, uint256 value) internal {
        uint256 toBalance = StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, to))).value;
        StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, to))).value = toBalance + value;

        uint256 currentTotalSupply = StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value;
        require(type(uint256).max - value >= currentTotalSupply, "_mint: totalSupply overflow");
        StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value = currentTotalSupply + value;

        emit Transfer(address(0), to, value);
    }

    /**
    * @notice Burns a specific amount of tokens.
    * @param from Address from which tokens to be burned
    * @param value The amount of tokens to be burned.
    */
    function _burn(address from, uint256 value) internal {
        uint256 fromBalance = StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, from))).value;
        require(fromBalance >= value, "_burn: Insufficient funds");
        StorageSlot.getUint256Slot(keccak256(abi.encode(_BALANCES_SLOT, from))).value = fromBalance - value;

        uint256 currenttotalSupply = StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value;
        StorageSlot.getUint256Slot(_TOTAL_SUPPLY_SLOT).value = currenttotalSupply - value;

        emit Transfer(from, address(0), value);
    }

    


    /**
     * @notice Query if a contract implements an interface
     * @param interfaceID The interface identifier, as specified in ERC-165
     * @dev Interface identification is specified in ERC-165
     * @dev https://github.com/ethereum/EIPs/blob/master/EIPS/eip-165.md
     * @return `true` if the contract implements `interfaceID` and `interfaceID` is not 0xffffffff, `false` otherwise
     */
    function supportsInterface(bytes4 interfaceID) public pure virtual override returns (bool) {
        if (
            interfaceID == type(IERC165).interfaceId ||
            interfaceID == type(IERC20).interfaceId ||
            interfaceID == type(IERC20WithRoles).interfaceId ||
            interfaceID == type(IERC20Burnable).interfaceId ||
            interfaceID == type(IERC20Mintable).interfaceId ||
            interfaceID == type(IERC20Events).interfaceId ||
            interfaceID == type(IAccessControl).interfaceId
        ) {
            return true;
        }
        return interfaceID == 0xffffffff ? false : false;
    }
}
