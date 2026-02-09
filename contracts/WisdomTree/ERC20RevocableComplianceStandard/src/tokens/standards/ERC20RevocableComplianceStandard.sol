// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./ERC20RevocableStandard.sol";
import "../interfaces/ICompliance.sol";
import "../interfaces/erc20/IERC20RevocableCompliance.sol";

/**
 * @title Init ERC20RevocableComplianceToken package
 */
contract ERC20RevocableComplianceStandard is
    ERC20RevocableStandard,
    IERC20RevocableCompliance
{

    // Whitelist context address
    bytes32 internal constant _COMPLIANCE_ADDRESS_SLOT = keccak256("proxy.complianceAddress");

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
        require(isAddressWhitelisted(msg.sender, to, value), "transfer: Address not whitelisted");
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
        require(isAddressWhitelisted(from, to, tokens), "transferFrom: Address not whitelisted");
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
        require(isAddressWhitelisted(address(0), to, value), "mint: Address not whitelisted");
        _mint(to, value);
    }

    /**
     * @notice Clawback method which provides an allowance for an authorized
     * @notice party to move tokens between any accounts
     * @param from Address from which tokens will be removed
     * @param to The recipient address
     * @param value Value which will be transferred
     */
    function clawback(
        address from,
        address to,
        uint256 value
    ) external virtual override notPaused onlyRole(REGISTRAR_ROLE) verifyInputs(to, value) notFrozen(to) {
        require(isAddressWhitelisted(from, to, value), "clawback: Address not whitelisted");
        require(from != address(0x00), "clawback: Invalid address");
        _transfer(from, to, value);

        emit Clawback(from, to, value);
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

        address[] memory from = new address[](_toList.length);
        for (uint256 i = 0; i < _toList.length; ++i) {
            from[i] = msg.sender;
        }
        require(_areWhitelisted(from, _toList, _amounts), "batchTransfer: One or more addresses not whitelisted");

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

        address[] memory from = new address[](_toList.length);
        require(_areWhitelisted(from, _toList, _amounts), "batchMint: One or more addresses not whitelisted");

        for (uint256 i = 0; i < len_; ++i) {
            require(_toList[i] != address(0x00), "batchMint: Invalid address");
            require(_amounts[i] > 0x00, "batchMint: Invalid value");
            require(!_isFrozen(_toList[i]), "batchMint: Frozen");
            _mint(_toList[i], _amounts[i]);
        }
    }

    /**
     *  @dev See {ERC20Batch-batchClawback}.
     */
    function batchClawback(
        address[] calldata _fromList,
        address[] calldata _toList,
        uint256[] calldata _amounts
    ) external virtual override notPaused onlyRole(REGISTRAR_ROLE) {
        require(_areWhitelisted(_fromList, _toList, _amounts), "batchClawback: One or more addresses not whitelisted");
        uint256 len_ = _toList.length;
        require(len_ == _amounts.length && len_ == _fromList.length, "batchClawback: Inconsistent input array lengths");

        for (uint256 i = 0; i < len_; ++i) {
            require(_toList[i] != address(0x00), "batchClawback: Invalid address");
            require(_fromList[i] != address(0x00), "batchClawback: Invalid address");
            require(_amounts[i] > 0x00, "batchClawback: Invalid value");
            require(!_isFrozen(_toList[i]), "batchClawback: Frozen");
            _transfer(_fromList[i], _toList[i], _amounts[i]);

            emit Clawback(_fromList[i], _toList[i], _amounts[i]);
        }
    }

    /**
     * @notice Add compliance to token
     * @param context address of the Context to be removed
     */
    function setCompliance(address context) external override onlyRole(DEFAULT_ADMIN_ROLE) {
        require(context != address(0x00), "0x address");
        require(
            IERC165(context).supportsInterface(type(ICompliance).interfaceId),
            "Context does not support ICompliance interface"
        );
        StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value = context;
        emit ComplianceAdded(context);
    }

    /**
     * @notice Remove compliance from token
     */
    function removeCompliance() external override onlyRole(DEFAULT_ADMIN_ROLE) {
        require(StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value != address(0x00), "compliance is already 0x");
        address _context = StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value;
        StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value = address(0x00);
        emit ComplianceRemoved(_context);
    }

    /**
     * @notice Returns the compliance address from token
     */
    function getCompliance() external view override returns (address) {
        return StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value;
    }

    /**
     * @notice Verify that an address is whitelisted. If no whitelist is set, the check is skipped.
     * @param from The address from which the tokens will be sent
     * @param to The address to which the tokens will be sent
     * @param amount The amount of tokens to be transferred
     * @return bool True if the transfer is compliant, false otherwise.
     */
    function isAddressWhitelisted(address from, address to, uint256 amount) public view override returns (bool) {
        if (StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value == address(0x00)) {
            return true; // No whitelist set, skip the check
        }

        return ICompliance(StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value).canTransfer(from, to, amount);
    }

    /**
     * @notice Verify that addresses are whitelisted.
     * Returns true if there is no whitelist or if all from and to addresses are whitelisted.
     * @param fromList The array of sender addresses to verify
     * @param toList The array of recipient addresses to verify
     * @param amounts The array of token amounts to verify
     */
    function _areWhitelisted(address[] memory fromList, address[] memory toList, uint256[] memory amounts) internal view returns (bool) {
        if (StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value == address(0x00)) {
            return true;
        }

        for (uint256 i = 0; i < toList.length; ++i) {
            require(toList[i] != address(0x00), "verifyInputs: Invalid address");

            if (!ICompliance(StorageSlot.getAddressSlot(_COMPLIANCE_ADDRESS_SLOT).value).canTransfer(fromList[i], toList[i], amounts[i])) {
            return false;
            }
        }
        return true;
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
            interfaceID == type(IERC20RevocableCompliance).interfaceId ||
            super.supportsInterface(interfaceID)
        ) {
            return true;
        }
        return interfaceID == 0xffffffff ? false : false;
    }
}
