// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract DefiGovernanceToken is Ownable, ReentrancyGuard {
    // TODO: Implement ERC-20 governance token with voting, delegation and timelock
    constructor() Ownable(msg.sender) {}
}
