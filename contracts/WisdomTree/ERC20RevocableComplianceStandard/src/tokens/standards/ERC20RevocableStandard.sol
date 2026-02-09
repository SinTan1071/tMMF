// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./ERC20ControlledStandard.sol";

/**
 * @title ERC20RevocableStandard
 * @dev Implementation of the revocable ERC20 token standard with additional functionalities.
 */
contract ERC20RevocableStandard is 
    ERC20ControlledStandard, 
    IERC20Clawback, 
    IERC20BatchClawback, 
    IERC20ClawbackEvents 
{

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
        require(from != address(0x00), "clawback: Invalid address");
        _transfer(from, to, value);

        emit Clawback(from, to, value);
    }

    /**
     *  @dev See {ERC20Batch-batchClawback}.
     */
    function batchClawback(
        address[] calldata _fromList,
        address[] calldata _toList,
        uint256[] calldata _amounts
    ) external virtual override notPaused onlyRole(REGISTRAR_ROLE) {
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
     * @notice Query if a contract implements an interface
     * @param interfaceID The interface identifier, as specified in ERC-165
     * @dev Interface identification is specified in ERC-165
     * @dev https://github.com/ethereum/EIPs/blob/master/EIPS/eip-165.md
     * @return `true` if the contract implements `interfaceID` and `interfaceID` is not 0xffffffff, `false` otherwise
     */
    function supportsInterface(bytes4 interfaceID) public pure virtual override returns (bool) {
        if (
            interfaceID == type(IERC20Clawback).interfaceId ||
            interfaceID == type(IERC20BatchClawback).interfaceId ||
            interfaceID == type(IERC20ClawbackEvents).interfaceId ||
            super.supportsInterface(interfaceID)
        ) {
            return true;
        }
        return interfaceID == 0xffffffff ? false : false;
    }
}
