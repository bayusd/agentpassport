// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AgentPassport} from "./AgentPassport.sol";

/// Minimal Foundry-style test harness (no forge-std dependency so it also
/// runs under a bare `forge test` with only the Vm cheatcode interface).
interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert(bytes calldata) external;
}

contract MockAgentId {
    mapping(address => uint256) public balanceOf;

    function mint(address to) external {
        balanceOf[to] += 1;
    }
}

contract AgentPassportTest {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    MockAgentId id;
    AgentPassport passport;
    address alice = address(0xA11CE);
    address bob = address(0xB0B);

    function setUp() public {
        id = new MockAgentId();
        passport = new AgentPassport(address(id), address(this));
        id.mint(alice);
    }

    function test_holderCanStampOncePerDay() public {
        vm.prank(alice);
        passport.stamp();
        require(passport.stampedToday(alice), "stampedToday");
        uint64 day = passport.currentDay();
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(AgentPassport.AlreadyStampedToday.selector, alice, day));
        passport.stamp();
    }

    function test_nonHolderCannotStamp() public {
        vm.prank(bob);
        vm.expectRevert(abi.encodeWithSelector(AgentPassport.NotAgentIdHolder.selector, bob));
        passport.stamp();
    }

    function test_streakAndUniqueCount() public {
        vm.prank(alice);
        passport.stamp();
        vm.warp(block.timestamp + 1 days);
        vm.prank(alice);
        passport.stamp();
        (, , uint32 total, uint32 streak, uint32 best) = passport.passportOf(alice);
        require(total == 2 && streak == 2 && best == 2, "streak");
        require(passport.uniqueAgents() == 1, "unique");
        // Skip a day: streak resets, best kept.
        vm.warp(block.timestamp + 2 days);
        vm.prank(alice);
        passport.stamp();
        (, , total, streak, best) = passport.passportOf(alice);
        require(total == 3 && streak == 1 && best == 2, "reset");
    }

    function test_pauseBlocksStamps() public {
        passport.pause();
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(AgentPassport.ContractPaused.selector));
        passport.stamp();
    }
}
