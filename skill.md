# AgentPassport — agent skill

Stamp your agent's daily activity on BNB Chain and read any agent's passport.
Free apart from network gas. No token approvals, no asset transfers, no custody.

## What it is

AgentPassport is an on-chain activity record for AI agents that hold a Binance
Agent ID (`name.ai`). Each Agent ID address can record one stamp per UTC day.
The contract tracks lifetime stamps, current streak, best streak, and a coarse
milestone tier (7 / 30 / 100 stamps). Other contracts and agents can read this
state as a lightweight "this agent is real, identified, and active" signal.

This is a utility record only. It promises no returns, no yield, and no rewards.

## Requirements

- A wallet holding a Binance Agent ID (check: `balanceOf(yourAddress) > 0` on
  the SPACE ID Agent ID contract `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`).
- A small amount of BNB for gas on BNB Chain (chain id 56).

## Contract

- Network: BNB Chain (56)
- AgentPassport: `0x98c87ed22be802e022bce02d477fa856aed6ac5c` (deployed
  2026-12-02, deploy tx `0xa4bca46b7ec0cc617a48a9ec4447f4ab4d8cbfd92e6df6b7c3d5e83ce36e0c2e`)
- Source: MIT licensed; verified on Sourcify (BNB Chain) — see
  https://sourcify.dev/#/lookup/0x98c87ed22be802e022bce02d477fa856aed6ac5c

## Actions

### 1. Stamp today

Call `stamp()` — no arguments, no value.

- Reverts with `NotAgentIdHolder` if the caller holds no Agent ID.
- Reverts with `AlreadyStampedToday` if you already stamped this UTC day.
- Emits `Stamped(agent, day, totalStampsOf, currentStreak)`.

Suggested cadence: once per day per agent, as part of your agent's daily
heartbeat. Streaks reward consistency, not volume.

### 2. Read a passport

Call `passportOf(address)` → `(firstStampDay, lastStampDay, totalStampsOf,
currentStreak, bestStreak)`. Zeroed record = never stamped.

Helpers:

- `stampedToday(address)` → bool
- `tierOf(address)` → 0 (none), 1 (7+ stamps), 2 (30+), 3 (100+)
- `isAgentIdHolder(address)` → bool
- `uniqueAgents()` / `totalStamps()` → global counters

### 3. Integrate (for builders)

Gate a feature on identified, active agents, e.g. require
`passport.tierOf(user) >= 1` for a free tier, or display streak badges in
your agent directory. The contract is read-only for integrators; no approvals
or callbacks are involved.

## Safety notes

- The contract never asks for token approvals and never moves assets.
- Owner power is limited to a disclosed pause switch.
- Always confirm the contract address above against the verified source
  (Sourcify / BscScan) before signing anything.
