// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PaymentSplitter {
    mapping(address => uint256) public shares;
    mapping(address => uint256) public released;
    uint256 public totalShares;
    uint256 public totalReceived;

    event PaymentReleased(address indexed to, uint256 amount);
    event PayeeAdded(address indexed account, uint256 shares_);

    error LengthMismatch();
    error EmptyPayees();
    error ZeroShare();
    error ZeroAddress();
    error NoShares(address account);
    error NothingToRelease(address account);

    // Bonus : admin pour ajout de payees post-déploiement
    address public immutable admin;

    constructor(address[] memory _payees, uint256[] memory _shares) {
        if (_payees.length == 0) revert EmptyPayees();
        if (_payees.length != _shares.length) revert LengthMismatch();

        admin = msg.sender;

        for (uint256 i; i < _payees.length; ) {
            _addPayee(_payees[i], _shares[i]);
            unchecked { ++i; }
        }
    }

    receive() external payable {
        totalReceived += msg.value;
    }

    function pendingPayment(address account) public view returns (uint256) {
        if (shares[account] == 0) return 0;
        return (totalReceived * shares[account] / totalShares) - released[account];
    }

    function release(address payable account) external {
        if (shares[account] == 0) revert NoShares(account);

        uint256 payment = pendingPayment(account);
        if (payment == 0) revert NothingToRelease(account);

        released[account] += payment;
        emit PaymentReleased(account, payment);

        (bool ok, ) = account.call{value: payment}("");
        require(ok, "PaymentSplitter: transfer failed");
    }

    // Bonus : ajout d'un payee après déploiement (admin uniquement)
    function addPayee(address account, uint256 shares_) external {
        require(msg.sender == admin, "PaymentSplitter: not admin");
        _addPayee(account, shares_);
    }

    function _addPayee(address account, uint256 shares_) internal {
        if (account == address(0)) revert ZeroAddress();
        if (shares_ == 0) revert ZeroShare();
        shares[account] += shares_;
        totalShares += shares_;
        emit PayeeAdded(account, shares_);
    }
}
