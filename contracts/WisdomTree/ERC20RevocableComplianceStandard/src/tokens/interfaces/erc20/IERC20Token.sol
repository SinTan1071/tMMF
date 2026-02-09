// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

import "./IERC20Burnable.sol";
import "./IERC20Clawback.sol";
import "./IERC20.sol";
import "./IERC20WithRoles.sol";
import "./IERC20Mintable.sol";
import "./IERC20Pausable.sol";
import "./IERC20Freeze.sol";
import "./IERC20Events.sol";
import "./IERC20FreezeEvents.sol";
import "./IERC20PausableEvents.sol";
import "./IERC20ClawbackEvents.sol";
import "./IERC20BatchBasic.sol";
import "./IERC20BatchClawback.sol";
import "./IERC20BatchFreeze.sol";
import "../../../common/access-control/IAccessControl.sol";

/**
 * @title The comprehensive interface of ERC-20
 */
interface IERC20Token is
    IERC20Burnable,
    IERC20Clawback,
    IERC20,
    IERC20WithRoles,
    IERC20Mintable,
    IERC20Pausable,
    IERC20Freeze,
    IERC20Events,
    IERC20FreezeEvents,
    IERC20PausableEvents,
    IERC20ClawbackEvents,
    IERC20BatchBasic,
    IERC20BatchClawback,
    IERC20BatchFreeze,
    IAccessControl
{

}
