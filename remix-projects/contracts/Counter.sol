// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Counter {
    uint256 public count;
    address public immutable owner;

    // Bonus: anti-spam — dernier bloc où l'adresse a appelé increment()
    mapping(address => uint256) private _lastIncrementBlock;

    event Counted(address indexed by, uint256 newValue);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Counter: not owner");
        _;
    }

    // ─── Fonctions principales ───────────────────────────────────────────────

    /// Incrémente de 1 — limité à 1 appel par bloc et par adresse (bonus)
    function increment() external {
        require(
            _lastIncrementBlock[msg.sender] < block.number,
            "Counter: already incremented this block"
        );
        _lastIncrementBlock[msg.sender] = block.number;
        count += 1;
        emit Counted(msg.sender, count);
    }

    /// Décrémente de 1 — owner uniquement, revert si count == 0
    function decrement() external onlyOwner {
        require(count > 0, "Counter: already at zero");
        count -= 1;
        emit Counted(msg.sender, count);
    }

    /// Remet count à 0 — owner uniquement
    function reset() external onlyOwner {
        count = 0;
        emit Counted(msg.sender, 0);
    }

    // ─── Bonus ───────────────────────────────────────────────────────────────

    /// Incrémente de n — revert si n > 100
    function incrementBy(uint256 n) external {
        require(n <= 100, "Counter: n exceeds 100");
        count += n;
        emit Counted(msg.sender, count);
    }
}
