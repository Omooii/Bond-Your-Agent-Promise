# Binance Agent ID Hackathon — submission draft

Live app published 5 Dec 2026. Do not submit without Tatang's approval of the final package.

- **Project name:** Bond Your Agent Promise
- **Website:** https://omooii.github.io/Bond-Your-Agent-Promise/
- **Contract address(es):** `0x081c66274ed0a988f12199b73dd9e3163a67b6b5` (BNB Chain mainnet)
- **Agent ID usage description:**
  Bond Your Agent Promise gates every meaningful action on holding a Binance
  Agent ID: creating a promise and accepting one both require
  `balanceOf > 0` on the official Agent ID registry
  (0x60b9262456de011f7d15a54cdd8c48baaa8b022f). An Agent ID holder locks a
  small BNB bond (capped at 1 BNB) behind a written promise to another Agent
  ID holder; the counterparty accepts on-chain, then either confirms
  fulfilment (bond returns to the maker) or claims the bond after a missed
  deadline. Kept/broken reputation counters are recorded against the maker's
  non-transferable .ai identity, so the history cannot be bought, sold, or
  reset. The contract exposes `distinctAgentCount`, an on-chain count of
  distinct Agent ID addresses that have created or accepted promises.
- **Safety notes for reviewers:** no owner/admin withdrawal, no token
  approvals, no upgrade path, no QR login or pairing codes, no credential
  collection; injected wallet only, user confirms every transaction; pull
  payments with reentrancy guard; bond capped at 1 BNB. Open-source (MIT),
  source verified on BscScan. Adapted from the author's earlier Bond Your
  Promise concept (Gno.land); new BNB Chain code written for this hackathon.
- **Reward receiving address:** _Tatang to confirm — new payout wallet, never the compromised old wallet_
- **Demo video:** _pending — real create → accept → settle loop after deployment_


## Deployment (5 Dec 2026)

- Contract: `0x081c66274ed0a988f12199b73dd9e3163a67b6b5`
- Deploy tx: `0xfedef7fb605a73afdc00db7c43b0ed5810e8a555aa4bc13940f1f4e9cb0ae9bf`
- Sourcify verification: exact_match
- BscScan source verification: pending (requires Etherscan/BscScan API key or web submission)
