// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title AgentPassport — Agent-ID-gated agent activity passport (BNB Chain)
/// @notice Free daily "stamp" + on-chain activity record for AI agents that
///         hold a Binance Agent ID (SPACE ID `name.ai` NFT). Other contracts
///         and agents can read passport state to gate or score interactions.
/// @dev    No asset custody, no token approvals, no transfers. The only owner
///         power is a disclosed pause switch (see `paused`). Agent ID holder
///         check = `balanceOf(address) > 0` on the SPACE ID Agent ID contract.
///         Built for the Binance Agent ID Hackathon (Application Innovation).
///         This is a utility/activity record — it promises no returns, no
///         yield, and holds no user funds.

interface IAgentId {
    function balanceOf(address owner) external view returns (uint256);
}

contract AgentPassport {
    /// @notice SPACE ID Agent ID contract on BNB Chain (name.ai NFT).
    IAgentId public immutable agentId;

    /// @notice Contract owner (set explicitly at deployment). Powers: pause/unpause only.
    address public owner;

    /// @notice Disclosed emergency pause. While true, stamps revert.
    bool public paused;

    /// @notice Total stamps ever recorded (all agents).
    uint256 public totalStamps;

    /// @notice Number of distinct Agent ID addresses that have stamped.
    uint256 public uniqueAgents;

    struct Passport {
        uint64 firstStampDay; // UTC day index of first stamp
        uint64 lastStampDay; // UTC day index of most recent stamp
        uint32 totalStampsOf; // lifetime stamps
        uint32 currentStreak; // consecutive-day streak ending at lastStampDay
        uint32 bestStreak; // longest streak achieved
    }

    mapping(address => Passport) private _passports;

    event Stamped(address indexed agent, uint64 indexed day, uint32 totalStampsOf, uint32 currentStreak);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed from, address indexed to);

    error NotAgentIdHolder(address caller);
    error AlreadyStampedToday(address caller, uint64 day);
    error ContractPaused();
    error NotOwner(address caller);
    error ZeroAddress();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        _;
    }

    constructor(address agentIdContract, address owner_) {
        if (agentIdContract == address(0) || owner_ == address(0)) revert ZeroAddress();
        agentId = IAgentId(agentIdContract);
        owner = owner_;
    }

    /// @notice True if `account` holds at least one Agent ID.
    function isAgentIdHolder(address account) public view returns (bool) {
        return agentId.balanceOf(account) > 0;
    }

    /// @notice Current UTC day index (days since unix epoch).
    function currentDay() public view returns (uint64) {
        return uint64(block.timestamp / 1 days);
    }

    /// @notice Record today's stamp for the caller. One stamp per Agent ID
    ///         address per UTC day. Free apart from network gas; no assets
    ///         move and no approvals are requested.
    function stamp() external {
        if (paused) revert ContractPaused();
        if (!isAgentIdHolder(msg.sender)) revert NotAgentIdHolder(msg.sender);

        uint64 day = currentDay();
        Passport storage p = _passports[msg.sender];
        if (p.lastStampDay == day && p.totalStampsOf > 0) {
            revert AlreadyStampedToday(msg.sender, day);
        }

        if (p.totalStampsOf == 0) {
            p.firstStampDay = day;
            p.currentStreak = 1;
            uniqueAgents += 1;
        } else if (p.lastStampDay + 1 == day) {
            p.currentStreak += 1;
        } else {
            p.currentStreak = 1;
        }
        if (p.currentStreak > p.bestStreak) p.bestStreak = p.currentStreak;

        p.lastStampDay = day;
        p.totalStampsOf += 1;
        totalStamps += 1;

        emit Stamped(msg.sender, day, p.totalStampsOf, p.currentStreak);
    }

    /// @notice Full passport record for `account` (zeroed if never stamped).
    function passportOf(address account)
        external
        view
        returns (uint64 firstStampDay, uint64 lastStampDay, uint32 totalStampsOf, uint32 currentStreak, uint32 bestStreak)
    {
        Passport storage p = _passports[account];
        return (p.firstStampDay, p.lastStampDay, p.totalStampsOf, p.currentStreak, p.bestStreak);
    }

    /// @notice Milestone tier for `account`: 0 none, 1 = 7+ stamps,
    ///         2 = 30+ stamps, 3 = 100+ stamps. Read-only helper for
    ///         integrators that want a coarse activity signal.
    function tierOf(address account) external view returns (uint8) {
        uint32 n = _passports[account].totalStampsOf;
        if (n >= 100) return 3;
        if (n >= 30) return 2;
        if (n >= 7) return 1;
        return 0;
    }

    /// @notice True if `account` has already stamped today (UTC).
    function stampedToday(address account) external view returns (bool) {
        Passport storage p = _passports[account];
        return p.totalStampsOf > 0 && p.lastStampDay == currentDay();
    }

    // --- Owner powers (disclosed): pause switch + ownership transfer only. ---

    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyOwner {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }
}
