# Binance Agent ID Hackathon — submission draft

Live app published 5 Dec 2026. Do not submit without Tatang's approval of the final package.

- **Project name:** Bond Your Agent Promise
- **Website:** https://omooii.github.io/Bond-Your-Agent-Promise/
- **Contract address(es):** [`0x081c66274ed0a988f12199b73dd9e3163a67b6b5`](https://bscscan.com/address/0x081c66274ed0a988f12199b73dd9e3163a67b6b5) on **BNB Chain Mainnet (Chain ID 56)** — not testnet. Sourcify exact-match verified; BscScan source verified (Exact Match, compiler v0.8.26+commit.8a97fa7a, optimization Yes 200 runs, cancun EvmVersion; BscScan license field shows -NA-, repo license is MIT).
- **Agent ID usage description:**
  Bond Your Agent Promise gates every meaningful action on holding a Binance
  Agent ID: **both** the maker (`createPromise` sender) **and** the
  counterparty (`acceptPromise` sender) must hold a Binance Agent ID NFT,
  checked as `balanceOf > 0` on the official Agent ID registry
  (0x60b9262456de011f7d15a54cdd8c48baaa8b022f). The maker locks a
  small BNB bond (capped at 1 BNB) behind a written promise to another Agent
  ID holder; the counterparty accepts on-chain, then either confirms
  fulfilment or claims the bond after a missed deadline. Settlement is a
  pull payment: after `confirmKept` or `cancelPromise` the BNB is credited
  to the maker inside the contract (`credits`), and after `claimBroken` it
  is credited to the counterparty; the credited user must call
  `withdraw()` to receive the BNB in their wallet. Kept/broken reputation counters are recorded against the maker's
  non-transferable .ai identity, so the history cannot be bought, sold, or
  reset. The contract exposes `distinctAgentCount`, an on-chain count of
  distinct Agent ID addresses that have created or accepted promises.
- **Safety notes for reviewers:** no owner/admin withdrawal, no token
  approvals, no upgrade path, no QR login or pairing codes, no credential
  collection; injected wallet only, user confirms every transaction; pull
  payments with reentrancy guard; bond capped at 1 BNB. Open-source (MIT),
  Sourcify exact-match verified; BscScan source verified (Exact Match, compiler v0.8.26+commit.8a97fa7a, optimization Yes 200 runs, cancun EvmVersion; BscScan license field shows -NA-, repo license is MIT)
  Adapted from the author's earlier Bond Your
  Promise concept (Gno.land); new BNB Chain code written for this hackathon.
- **Reward receiving address:** `0x6aaF7887BB56104341B8887eFf79ec7fe35Da171` — Tatang's new payout wallet (never the compromised old wallet). **Final confirmation by Tatang required before form submission.**
- **Demo video:** _pending — contract already deployed on BNB Chain Mainnet (Chain ID 56); script/shot list in `docs/demo-script.md`; video will show a real create → accept → confirm → withdraw loop. No completed demo is claimed yet._


## Deployment (5 Dec 2026)

- Contract: [`0x081c66274ed0a988f12199b73dd9e3163a67b6b5`](https://bscscan.com/address/0x081c66274ed0a988f12199b73dd9e3163a67b6b5) on BNB Chain Mainnet (Chain ID 56)
- Deploy tx: `0xfedef7fb605a73afdc00db7c43b0ed5810e8a555aa4bc13940f1f4e9cb0ae9bf`
- Sourcify verification: exact-match verified
- BscScan source verification: **verified Exact Match** (confirmed from BscScan contract page 5 Dec 2026; compiler v0.8.26+commit.8a97fa7a, optimization Yes 200 runs, cancun EvmVersion; BscScan license field shows -NA-, repo license is MIT).
- BscScan verification inputs used: compiler `v0.8.26+commit.8a97fa7a`, optimization enabled (200 runs), cancun EvmVersion, repo license MIT (BscScan license field shows -NA-), constructor argument ABI-encoded: `00000000000000000000000060b9262456de011f7d15a54cdd8c48baaa8b022f`
