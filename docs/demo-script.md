# Demo script / shot list — Bond Your Agent Promise

Status: **script only. No completed demo video is claimed yet.** Record only
after two real Binance Agent ID holders agree to a tiny-bond loop and Tatang
approves each signing/spending step.

Target length: **75 seconds (0:00–1:15)**. Record the browser screen
(OBS / Loom / built-in screen recorder) at the live app:
https://omooii.github.io/Bond-Your-Agent-Promise/

Simple English narration, short sentences. Show real screens and real
transaction receipts; no fake traction, no simulated balances presented as
mainnet activity.

Contract `0x081c66274ed0a988f12199b73dd9e3163a67b6b5` on BNB Chain
Mainnet: BscScan shows **Source Code Verified, Exact Match** (compiler
v0.8.26, optimization 200 runs); Sourcify exact-match also verified.

## Safety frame (say on camera / show as caption)

- BNB Chain **Mainnet (Chain ID 56)** — real BNB, tiny bond only
  (**0.0001 BNB** for this demo).
- **Both** maker and counterparty must hold a Binance Agent ID NFT from
  registry `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`.
- Deadline must be at least **1 hour** (contract range: 1 hour to 90 days).
- Counterparty is the sole judge of fulfilment. A dishonest counterparty can
  refuse to confirm and claim after the deadline; an inactive counterparty
  can lock the bond permanently. Trusted counterparty only.
- Settlement is a pull payment: BNB is credited inside the contract first
  (`credits`); the credited user must call **Withdraw** (`withdraw()`).
  BNB does not arrive in the wallet automatically.
- AI-assisted self-audit only, not an independent audit. No prize or return
  is promised.

## Shot list (exact 75-second sequence)

1. **0:00–0:15 — Connect Wallet & Agent ID check.** Connect the maker
   wallet on BNB Chain Mainnet (Chain ID 56). Show the **Agent ID holder ✓**
   badge and the current `distinctAgentCount`.
   Narration: "Bond Your Agent Promise, live on BNB Chain mainnet. Both
   sides must hold a Binance Agent ID."
2. **0:15–0:35 — Create Promise.** Enter the counterparty address (also an
   Agent ID holder), bond **0.0001 BNB**, a deadline at least 1 hour ahead,
   and a clear promise title. Click **Create** and confirm the transaction
   in the wallet. Show the promise ID and status `Open`.
   Narration: "The maker locks a tiny bond behind a written promise."
3. **0:35–0:55 — Accept & Confirm Kept.** Switch to the counterparty
   wallet, load the promise ID, check terms/bond/deadline, click **Accept**
   and confirm. After fulfilment, click **Confirm Kept** and confirm.
   Show status changing `Active` → `Kept`.
   Narration: "The counterparty accepts on-chain, then confirms the promise
   was kept."
4. **0:55–1:15 — Withdraw & verify.** Switch back to the maker wallet.
   Show the maker `credits` balance increased inside the contract, click
   **Withdraw** to pull the BNB back to the wallet, then show the
   withdrawal transaction hash and/or reputation lookup with maker
   **kept +1**.
   Narration: "The bond was credited inside the contract. The maker
   withdraws, and the kept record stays with the .ai name. Tiny bond,
   trusted counterparty only."

## Evidence to capture while recording

- Promise ID and create/accept/confirm/withdraw transaction hashes.
- Before/after `distinctAgentCount`, maker `credits`, and maker reputation
  `kept` counter.
- Contract address and Chain ID 56 visible at least once.
- Do not show seed phrases, private keys, pairing codes, API keys, or
  unrelated wallet balances. Blur notifications.

## Do not claim

- Do not claim 30 holders, traction, revenue, or a prize unless verified
  on-chain / officially announced.
- BscScan source verification is done (Source Code Verified, Exact Match);
  do not present the old "BscScan pending" status.
- Do not present testnet, local tests, or this script as a completed
  mainnet demo.
