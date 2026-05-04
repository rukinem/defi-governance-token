// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract DefiGovernanceToken is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct Position { address user; address token; uint256 amount; uint256 timestamp; bool isActive; }
    mapping(uint256 => Position) public positions;
    mapping(address => uint256[]) public userPositions;
    uint256 public positionCount;
    uint256 public protocolFee;

    event PositionOpened(uint256 indexed positionId, address indexed user, address token, uint256 amount);
    event PositionClosed(uint256 indexed positionId, address indexed user, uint256 amount);

    constructor() Ownable(msg.sender) { protocolFee = 30; }

    function openPosition(address _token, uint256 _amount) external nonReentrant returns (uint256) {
        require(_amount > 0, "Amount must be > 0");
        IERC20(_token).safeTransferFrom(msg.sender, address(this), _amount);
        uint256 positionId = positionCount++;
        positions[positionId] = Position(msg.sender, _token, _amount, block.timestamp, true);
        userPositions[msg.sender].push(positionId);
        emit PositionOpened(positionId, msg.sender, _token, _amount);
        return positionId;
    }

    function closePosition(uint256 _positionId) external nonReentrant {
        Position storage pos = positions[_positionId];
        require(pos.user == msg.sender, "Not owner"); require(pos.isActive, "Not active");
        pos.isActive = false;
        uint256 fee = (pos.amount * protocolFee) / 10000;
        IERC20(pos.token).safeTransfer(msg.sender, pos.amount - fee);
        if (fee > 0) IERC20(pos.token).safeTransfer(owner(), fee);
        emit PositionClosed(_positionId, msg.sender, pos.amount - fee);
    }

    function setProtocolFee(uint256 _fee) external onlyOwner { require(_fee <= 500, "Fee too high"); protocolFee = _fee; }
}