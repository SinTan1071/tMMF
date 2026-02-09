// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../common/BaseERC20.sol";

/**
 * @title ERC20BasicStandard
 * @dev Implementation of a basic ERC20 token standard with Access Control and beacon-based upgradeability.
 */
contract ERC20BasicStandard is 
    BaseERC20, 
    IERC20BatchBasic
{

    /**
     *  @dev See {ERC20Batch-batchTransfer}.
     */
    function batchTransfer(address[] calldata _toList, uint256[] calldata _amounts) external virtual override {
        uint256 len_ = _toList.length;
        require(len_ == _amounts.length, "batchTransfer: Inconsistent input array lengths");

        for (uint256 i = 0; i < len_; ++i) {
            require(_toList[i] != address(0x00), "batchTransfer: Invalid address");
            require(_amounts[i] > 0, "batchTransfer: Amount must be greater than zero");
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
        onlyRole(REGISTRAR_ROLE)
    {
        uint256 len_ = _toList.length;
        require(len_ == _amounts.length, "batchMint: Inconsistent input array lengths");

        for (uint256 i = 0; i < len_; ++i) {
            require(_toList[i] != address(0x00), "batchMint: Invalid address");
            require(_amounts[i] > 0x00, "batchMint: Invalid value");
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
     * @notice Query if a contract implements an interface
     * @param interfaceID The interface identifier, as specified in ERC-165
     * @dev Interface identification is specified in ERC-165
     * @dev https://github.com/ethereum/EIPs/blob/master/EIPS/eip-165.md
     * @return `true` if the contract implements `interfaceID` and `interfaceID` is not 0xffffffff, `false` otherwise
     */
    function supportsInterface(bytes4 interfaceID) public pure virtual override returns (bool) {
        if (
            interfaceID == type(IERC20BatchBasic).interfaceId ||
            super.supportsInterface(interfaceID)
        ) {
            return true;
        }
        return interfaceID == 0xffffffff ? false : false;
    }
}
