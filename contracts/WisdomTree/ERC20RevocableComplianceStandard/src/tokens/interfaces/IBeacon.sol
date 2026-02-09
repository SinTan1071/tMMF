// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IBeacon {
    function implementation() external view returns (address);
}
