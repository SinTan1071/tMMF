// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./ERC20BasicStandard.sol";

/**
 * @title ERC20ControlledStandard
 * @dev Implementation of the controlled ERC20 token standard with additional functionalities.
 */
contract ERC20ControlledStandard is 
    ERC20BasicStandard, 
    IERC20Freeze,
    IERC20BatchFreeze,
    IERC20FreezeEvents,
    IERC20Pausable,
    IERC20PausableEvents
{
    // Transfers status (paused || not paused)
    bytes32 internal constant _PAUSED_SLOT = keccak256("proxy.paused");
    
    // Stores accounts that are frozen
    bytes32 internal constant _FROZEN_SLOT = keccak256("proxy.frozen");

     /**
     * @notice Modifier to make a function callable only when the account is not frozen.
     */
    modifier notFrozen(address account) {
        require(!_isFrozen(account), "notFrozen: Frozen");
        _;
    }

    /**
     * @notice Modifier to make a function callable only when the account is frozen.
     */
    modifier frozen(address account) {
        require(_isFrozen(account), "frozen: Not frozen");
        _;
    }

    /**
    * @notice Modifier to make a function callable only when the contract is not paused.
    */
    modifier notPaused() {
        require(!StorageSlot.getBooleanSlot(_PAUSED_SLOT).value, "notPaused: Paused");
        _;
    }

    /**
    * @notice Modifier to make a function callable only when the contract is paused.
    */
    modifier onlyPaused() {
        require(StorageSlot.getBooleanSlot(_PAUSED_SLOT).value, "onlyPaused: Not paused");
        _;
    }

    /**
    * @notice Called by the registrar to pause, triggers stopped state
    */
    function pause() external override onlyRole(REGISTRAR_ROLE) notPaused {
        StorageSlot.getBooleanSlot(_PAUSED_SLOT).value = true;
        emit Pause();
    }

    /**
    * @dev called by the registrar to unpause, returns to normal state
    */
    function unpause() external override onlyRole(REGISTRAR_ROLE) onlyPaused {
        StorageSlot.getBooleanSlot(_PAUSED_SLOT).value = false;
        emit Unpause();
    }

    /**
     * @dev Approve the passed address to spend the specified amount of tokens on behalf of msg.sender.
     * @dev Beware that changing an allowance with this method brings the risk that someone may use both the old
     * @dev and the new allowance by unfortunate transaction ordering. One possible solution to mitigate this
     * @dev race condition is to first reduce the spender's allowance to 0 and set the desired value afterwards:
     * @dev https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     * @dev Allows setting the allowance to zero for frozen addresses.
     * @param spender The address which will spend the funds.
     * @param tokens The amount of tokens to be spent.
     */
    function approve(address spender, uint256 tokens)
        external
        virtual
        override
        notPaused
        notFrozen(msg.sender)
        returns (bool)
    {
        require(spender != address(0x00), "approve: No spender");
        require(spender != msg.sender, "approve: Same spender");
        require(tokens==0 || !_isFrozen(spender), "approve: Spender is frozen");
        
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
    function transfer(address to, uint256 value)
        external
        virtual
        override
        notPaused
        notFrozen(msg.sender)
        notFrozen(to)
        returns (bool)
    {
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
    ) external virtual override notPaused notFrozen(from) notFrozen(msg.sender) notFrozen(to) returns (bool) {
        require(to != address(0x00), "transfer: Invalid address");
        return _transferFrom(from, to, tokens);
    }

    /**
     * @notice Function to mint tokens
     * @param to The address that will receive the minted tokens
     * @param value The amount of tokens to mint
     */
    function mint(address to, uint256 value)
        external
        virtual
        override
        notPaused
        onlyRole(REGISTRAR_ROLE)
        verifyInputs(to, value)
        notFrozen(to)
    {
        _mint(to, value);
    }

    /**
     * @notice Burns a specific amount of tokens for selected address
     * @notice Protected by permission module
     * @param from Address from which tokens were burned
     * @param value The amount of token to be burned
     */
    function burn(address from, uint256 value)
        external
        virtual
        override
        notPaused
        onlyRole(REGISTRAR_ROLE)
        verifyInputs(from, value)
    {
        _burn(from, value);
    }

    /**
     * @notice Freeze the account balance
     * @param account Account to freeze
     */
    function freeze(address account) external override notFrozen(account) onlyRole(REGISTRAR_ROLE) {
        require(account != address(0x00), "freeze: Zero address");

        _freeze(account);
    }

    /**
     * @notice Unfreeze the account balance
     * @param account Account to unfreeze
     */
    function unfreeze(address account) external override notPaused frozen(account) onlyRole(REGISTRAR_ROLE) {
        require(account != address(0x00), "unfreeze: Zero address");

        _unfreeze(account);
    }

    /**
     *  @dev See {ERC20Batch-batchTransfer}.
     */
    function batchTransfer(address[] calldata _toList, uint256[] calldata _amounts)
        external
        virtual
        override
        notPaused
        notFrozen(msg.sender)
    {
        uint256 len_ = _toList.length;
        require(len_ == _amounts.length, "batchTransfer: Inconsistent input array lengths");

        for (uint256 i = 0; i < len_; ++i) {
            require(_toList[i] != address(0x00), "batchTransfer: Invalid address");
            require(_amounts[i] > 0, "batchTransfer: Amount must be greater than zero");
            require(!_isFrozen(_toList[i]), "batchTransfer: Frozen");
            _transfer(msg.sender, _toList[i], _amounts[i]);
        }
    }

    /**
     *  @dev See {ERC20Batch-batchMint}.
     */
    function batchMint(address[] calldata _toList, uint256[] calldata _amounts)
        external
        virtual
        override
        notPaused
        onlyRole(REGISTRAR_ROLE)
    {
        uint256 len_ = _toList.length;
        require(len_ == _amounts.length, "batchMint: Inconsistent input array lengths");

        for (uint256 i = 0; i < len_; ++i) {
            require(_toList[i] != address(0x00), "batchMint: Invalid address");
            require(_amounts[i] > 0x00, "batchMint: Invalid value");
            require(!_isFrozen(_toList[i]), "batchMint: Frozen");
            _mint(_toList[i], _amounts[i]);
        }
    }

    /**
     *  @dev See {ERC20Batch-batchBurn}.
     */
    function batchBurn(address[] calldata _userAddresses, uint256[] calldata _amounts)
        external
        virtual
        override
        notPaused
        onlyRole(REGISTRAR_ROLE)
    {
        uint256 len_ = _userAddresses.length;
        require(len_ == _amounts.length, "batchBurn: Inconsistent input array lengths");

        for (uint256 i = 0; i < len_; ++i) {
            require(_userAddresses[i] != address(0x00), "batchBurn: Invalid address");
            require(_amounts[i] > 0x00, "batchBurn: Invalid value");
            _burn(_userAddresses[i], _amounts[i]);
        }
    }

    /**
     *  @dev See {ERC20Batch-batchFreeze}.
     */
    function batchFreeze(address[] calldata _userAddresses) external override onlyRole(REGISTRAR_ROLE) {
        for (uint256 i = 0; i < _userAddresses.length; ++i) {
            require(_userAddresses[i] != address(0x00), "batchFreeze: Zero address");
            require(!_isFrozen(_userAddresses[i]), "batchFreeze: Frozen");
            _freeze(_userAddresses[i]);
        }
    }

    /**
     *  @dev See {ERC20Batch-batchUnfreeze}.
     */
    function batchUnfreeze(address[] calldata _userAddresses) external override notPaused onlyRole(REGISTRAR_ROLE) {
        for (uint256 i = 0; i < _userAddresses.length; ++i) {
            require(_userAddresses[i] != address(0x00), "batchUnfreeze: Zero address");
            require(_isFrozen(_userAddresses[i]), "batchUnfreeze: Not frozen");
            _unfreeze(_userAddresses[i]);
        }
    }

    /**
     * @return Bool flag - true if account is frozen
     * @param account Account to check for freeze
     */
    function isFrozen(address account) external view override returns (bool) {
        require(account != address(0x00), "isFrozen: Zero address");
        return _isFrozen(account);
    }

    /**
     * @notice Show whether a token is paused or not
     */
    function isPaused() external view override returns (bool) {
        return StorageSlot.getBooleanSlot(_PAUSED_SLOT).value;
    }


    /**
    * @notice Freeze the account balance
    * @param account Account to freeze
    */
    function _freeze(address account) internal {
        StorageSlot.getBooleanSlot(keccak256(abi.encode(_FROZEN_SLOT, account))).value = true;
        emit Freeze(account);
    }

    /**
    * @notice Unfreeze the account balance
    * @param account Account to unfreeze
    */
    function _unfreeze(address account) internal {
        StorageSlot.getBooleanSlot(keccak256(abi.encode(_FROZEN_SLOT, account))).value = false;
        emit Unfreeze(account);
    }

    /**
    * @return Bool flag - true if account is frozen
    * @param account Account to check for freeze
    */
    function _isFrozen(address account) internal view returns (bool) {
        return StorageSlot.getBooleanSlot(keccak256(abi.encode(_FROZEN_SLOT, account))).value;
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
            interfaceID == type(IERC20Freeze).interfaceId ||
            interfaceID == type(IERC20BatchFreeze).interfaceId ||
            interfaceID == type(IERC20FreezeEvents).interfaceId ||
            interfaceID == type(IERC20Pausable).interfaceId ||
            interfaceID == type(IERC20PausableEvents).interfaceId ||
            super.supportsInterface(interfaceID)
        ) {
            return true;
        }
        return interfaceID == 0xffffffff ? false : false;
    }
}
