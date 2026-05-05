// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Whitelist {
    // Bonus transferAdmin : on ne peut pas combiner immutable et transferAdmin,
    // donc admin est une variable de storage classique.
    address public admin;

    mapping(address => bool) public isWhitelisted;
    uint256 public whitelistedCount;

    // Bonus : timestamp à partir duquel l'adresse whitelistée est active (délai 24h)
    mapping(address => uint256) public activeFrom;

    event Whitelisted(address indexed user);
    event Unwhitelisted(address indexed user);
    event AdminTransferred(address indexed previousAdmin, address indexed newAdmin);

    error NotAdmin(address caller);
    error AlreadyWhitelisted(address user);
    error NotWhitelisted(address user);

    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin(msg.sender);
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    function addToWhitelist(address user) external onlyAdmin {
        if (isWhitelisted[user]) revert AlreadyWhitelisted(user);
        isWhitelisted[user] = true;
        activeFrom[user] = block.timestamp + 24 hours;
        unchecked { ++whitelistedCount; }
        emit Whitelisted(user);
    }

    function removeFromWhitelist(address user) external onlyAdmin {
        if (!isWhitelisted[user]) revert NotWhitelisted(user);
        isWhitelisted[user] = false;
        activeFrom[user] = 0;
        unchecked { --whitelistedCount; }
        emit Unwhitelisted(user);
    }

    function addBatch(address[] calldata users) external onlyAdmin {
        uint256 len = users.length;
        for (uint256 i; i < len; ) {
            address user = users[i];
            if (!isWhitelisted[user]) {
                isWhitelisted[user] = true;
                activeFrom[user] = block.timestamp + 24 hours;
                unchecked { ++whitelistedCount; }
                emit Whitelisted(user);
            }
            unchecked { ++i; }
        }
    }

    // Bonus : transfert de rôle admin
    function transferAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "Whitelist: zero address");
        emit AdminTransferred(admin, newAdmin);
        admin = newAdmin;
    }

    // Bonus : vérifie si une adresse whitelistée est passée au-delà du délai 24h
    function isActive(address user) external view returns (bool) {
        return isWhitelisted[user] && block.timestamp >= activeFrom[user];
    }
}
