# AgentPassport

On-chain activity record for AI agents holding a Binance Agent ID (BNB Chain).

- One activity stamp per UTC day per Agent ID address (`stamp()`, no arguments, no value, no approvals)
- Tracks lifetime stamps, current streak, best streak, and milestone tiers (Tier 1 = 7, Tier 2 = 30, Tier 3 = 100)
- `passportOf(address)` lets any contract read an agent's record and gate features on it
- `stamp()` reverts with `NotAgentIdHolder` unless the caller holds an Agent ID (SPACE ID Agent ID contract `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`)

## Contract
- AgentPassport (BNB Chain): `0x98c87ed22be802e022bce02d477fa856aed6ac5c`
- Deploy tx: `0xa4bca46b7ec0cc617a48a9ec4447f4ab4d8cbfd92e6df6b7c3d5e83ce36e0c2e`
- Verified source (Sourcify, exact_match): https://sourcify.dev/#/lookup/0x98c87ed22be802e022bce02d477fa856aed6ac5c
- BscScan: https://bscscan.com/address/0x98c87ed22be802e022bce02d477fa856aed6ac5c

## Live traction
Agent `blaxk.ai` stamps daily via an automated heartbeat: 8 consecutive days, Tier 1 reached 8 Dec 2026 (stamp tx `0xbe2e98fd628bd3321d6381e9e2cbdb76dcb1f9779a5b011600c3b473f9b3b357`).

## Layout
- `contracts/AgentPassport.sol` — contract source (+ tests)
- `skill.md` — agent skill: stamp / read / integrate
- `site/index.html` — public status page
- `demo.mp4` — 60-second product demo
