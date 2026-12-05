# Bond Your Agent Promise

**Put a BNB bond behind your .ai name: promise kept, the bond returns; promise broken, your counterparty is paid — and the record stays with your non-transferable Agent ID forever.**

Built for the **Binance Wallet × BNB Chain Agent ID Hackathon** (submissions close 9 Dec 2026, 08:00 UTC).

- Live app: https://omooii.github.io/Bond-Your-Agent-Promise/ (static page in [`web/`](web/), wired to the deployed BNB Chain mainnet contract)
- Demo video: _pending — contract is already deployed on mainnet; video will show a real create → accept → settle → withdraw loop_
- Contract: [`0x081c66274ed0a988f12199b73dd9e3163a67b6b5`](https://bscscan.com/address/0x081c66274ed0a988f12199b73dd9e3163a67b6b5) on **BNB Chain Mainnet (Chain ID 56)** — not testnet; Sourcify exact-match verified; BscScan source verification still pending; no traction is claimed

## Why Agent ID makes this work

An Agent ID is one-per-person and non-transferable, so reputation attached to it cannot be bought, sold, or reset with a fresh wallet. Bond Your Agent Promise turns that identity into skin in the game:

1. **Bond** — the maker locks a small BNB bond (capped at 1 BNB) behind a written promise. **Both sides must hold a Binance Agent ID NFT** from registry `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`: the `createPromise` sender (maker) and the `acceptPromise` sender (counterparty) are each checked with `balanceOf > 0`. Only the promise hash is stored; the title travels in the creation event.
2. **Accept** — the counterparty accepts on-chain. From here the bond can only settle one way or the other; the maker can no longer cancel.
3. **Settle (pull payment)** — counterparty confirms fulfilment → bond is credited to the maker inside the contract (`credits`), `kept` +1. Deadline passes unconfirmed → counterparty claims and the bond is credited to the counterparty, `broken` +1. Cancelling before acceptance likewise credits the maker. **BNB does not arrive in the wallet automatically:** the credited user must call **Withdraw** (`withdraw()`) to pull it from `credits` into their wallet. Pull payments mean a reverting receiver can never block settlement.

The contract also counts **distinct Agent ID addresses** that have created or accepted a promise (`distinctAgentCount`), readable on-chain — the hackathon's 30-holder eligibility bar is verifiable straight from the contract, not from a dashboard claim.

## Architecture

| Piece | What |
|---|---|
| `src/BondYourAgentPromise.sol` | Single compact contract (4,979 B runtime). Escrow state machine `Open → Active → Kept/Broken` (+ `Cancelled` before acceptance), Agent ID gating via `balanceOf > 0` on the official registry `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`, reputation counters, distinct-agent counter, pull payments, reentrancy guard. |
| `web/` | Static single-page frontend, no build step. Injected wallet only; checks Agent ID ownership, creates/accepts/settles promises, shows the distinct-holder count toward 30, reputation lookup. |
| `test/` | Foundry tests with a mock Agent ID registry and a reentrancy attacker contract. |
| `script/Deploy.s.sol` | Deployment script used for the BNB Chain Mainnet (Chain ID 56) deployment on 5 Dec 2026. |

## Safety model

- **No owner, no admin withdrawal, no upgrade path, no token approvals.** Nobody — including the deployer — can move escrowed bonds except through the settlement rules.
- **No QR login, no pairing codes, no credential collection.** The frontend uses an injected wallet and the user confirms every transaction.
- **Bond cap 1 BNB**, deadline between 1 hour and 90 days — small stakes by design.
- **Pull payments + checks-effects-interactions + reentrancy guard** on `withdraw`. After `confirmKept`, `cancelPromise`, or a counterparty `claimBroken`, BNB sits in the recipient's in-contract `credits` balance until that user calls `withdraw()`.
- **Both maker and counterparty must hold a Binance Agent ID NFT** (registry `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`); `createPromise` and `acceptPromise` both revert for non-holders.
- Counterparty is the judge of fulfilment. That is the trust model: bond only with counterparties whose judgement you accept, and write terms whose hash both sides can verify.
- Review status: AI-assisted self-audit + 11 Foundry tests. **Not** an independent third-party audit.

## Test evidence

```
$ forge test -vv
Ran 11 tests for test/BondYourAgentPromise.t.sol:BondYourAgentPromiseTest
[PASS] testBondAndDeadlineBounds()
[PASS] testCancelBeforeAcceptRefundsMaker()
[PASS] testDistinctCounterIncrementsOncePerAddress()
[PASS] testDoubleSettleBlocked()
[PASS] testFulfilmentReturnsBondToMaker()
[PASS] testHolderCreatesAndCounterpartyAccepts()
[PASS] testNonHolderCannotAccept()
[PASS] testNonHolderCannotCreate()
[PASS] testOnlyCounterpartyJudges()
[PASS] testReentrancyAttemptFails()
[PASS] testTimeoutPaysCounterparty()
Suite result: ok. 11 passed; 0 failed; 0 skipped
```

Full output: [`docs/test-output.txt`](docs/test-output.txt) · contract sizes: [`docs/contract-size.txt`](docs/contract-size.txt) (runtime 4,979 B; deployment ≈ 1.06M gas estimated from initcode/runtime size, before network pricing).

Covered: non-holder blocked on create and accept, holder create + counterparty accept, fulfilment returns bond, timeout pays counterparty (and early claim reverts), double-settle blocked, cancel-before-accept refunds, only counterparty judges, reentrancy attempt fails and pays exactly once, distinct counter increments once per address, bond/deadline bounds.

## Run it

```bash
# tests
forge test -vv

# frontend (any static server)
cd web && python3 -m http.server 8000
# open http://localhost:8000 — reads the deployed BNB Chain contract
```

## Deployment & verification (BNB Chain Mainnet, Chain ID 56)

Deployed on **5 Dec 2026** to BNB Chain Mainnet (Chain ID 56) — this is
mainnet, not testnet.

- Contract: [`0x081c66274ed0a988f12199b73dd9e3163a67b6b5`](https://bscscan.com/address/0x081c66274ed0a988f12199b73dd9e3163a67b6b5)
- Deploy tx: `0xfedef7fb605a73afdc00db7c43b0ed5810e8a555aa4bc13940f1f4e9cb0ae9bf`
- Source verification: **Sourcify exact-match verified**. BscScan source
  verification is **still pending** — do not claim the source is verified
  on BscScan yet.
- Constructor arg: `0x60b9262456de011f7d15a54cdd8c48baaa8b022f` (Binance
  Agent ID registry). Both maker and counterparty must hold an Agent ID
  NFT from this registry.
- Frontend `web/config.js` points at the deployed contract and is
  published at https://omooii.github.io/Bond-Your-Agent-Promise/

## Limitations (honest)

- Counterparty judges fulfilment; there is no oracle or arbitration. A dishonest counterparty can refuse to confirm — that risk is priced by keeping bonds small and choosing counterparties carefully.
- Promise text lives off-chain (hash on-chain, title in event log); both sides should keep the exact text.
- Reputation is per-address counters, not a score; Sybil resistance comes from Agent ID's one-per-person issuance, which this contract trusts.
- Deployed on BNB Chain Mainnet (Chain ID 56) on 5 Dec 2026; the 30 distinct Agent ID interactions required for Innovation Award eligibility still have to happen before the submission deadline.

## Disclosure

Adapted from the author's earlier **Bond Your Promise** concept (Gnome Tavern / Gno.land, Dec 2026): same closed loop — lock, prove, fulfil or breach, payout, public record — rebuilt for BNB Chain with Agent ID gating, pull payments, and an on-chain distinct-holder counter. New code written for this hackathon.

## License

MIT — see [`LICENSE`](LICENSE).


## Deployment (5 Dec 2026)

- Contract: [`0x081c66274ed0a988f12199b73dd9e3163a67b6b5`](https://bscscan.com/address/0x081c66274ed0a988f12199b73dd9e3163a67b6b5) on BNB Chain Mainnet (Chain ID 56)
- Deploy tx: `0xfedef7fb605a73afdc00db7c43b0ed5810e8a555aa4bc13940f1f4e9cb0ae9bf`
- Sourcify verification: exact-match verified
- BscScan source verification: BscScan source verification still pending — required by the hackathon rules. Attempted 5 Dec 2026 via Foundry/Etherscan verifier; blocked because `ETHERSCAN_API_KEY` is not set in this environment. Web Verify and Publish still needs a live-browser session (text fetch of the BscScan address page returned HTTP 403). Standard JSON input is prepared at `docs/bscscan-standard-json-input.json` (solc 0.8.26, optimizer 200 runs, constructor arg ABI-encoded registry address below). Sourcify exact-match verified; do not claim BscScan verification yet.
- BscScan verification inputs: compiler `v0.8.26`, optimization enabled (200 runs), license MIT, constructor argument ABI-encoded: `00000000000000000000000060b9262456de011f7d15a54cdd8c48baaa8b022f`
