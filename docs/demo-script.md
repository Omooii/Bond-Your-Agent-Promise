# Demo script / shot list — Bond Your Agent Promise

Status: **script only. No completed demo video is claimed yet.** Record only
after two real Binance Agent ID holders agree to a tiny-bond loop and Tatang
approves each signing/spending step.

Target length: 80–120 seconds. Simple English narration, short sentences.
Show real screens and real transaction receipts; no fake traction, no
simulated balances presented as mainnet activity.

## Safety frame (say on camera / show as caption)

- BNB Chain **Mainnet (Chain ID 56)** — real BNB, tiny bond only
  (suggested 0.0001 BNB).
- **Both** maker and counterparty must hold a Binance Agent ID NFT from
  registry `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`.
- Counterparty is the sole judge of fulfilment. A dishonest counterparty can
  refuse to confirm and claim after the deadline; an inactive counterparty
  can lock the bond permanently. Trusted counterparty only.
- Settlement is a pull payment: BNB is credited inside the contract first;
  the credited user must call **Withdraw** (`withdraw()`).
- AI-assisted self-audit only, not an independent audit. No prize or return
  is promised.

## Shot list

1. **Open (0–10s)** — Live app
   https://omooii.github.io/Bond-Your-Agent-Promise/ and contract
   `0x081c66274ed0a988f12199b73dd9e3163a67b6b5`.
   Narration: "This is Bond Your Agent Promise, live on BNB Chain mainnet.
   Your Agent ID name carries the record."
2. **Holder check (10–25s)** — Connect maker wallet; show Agent ID holder
   check passing for the maker. Show counterparty address and state that the
   counterparty must also hold an Agent ID.
   Narration: "Both sides must hold a Binance Agent ID. No Agent ID, no
   promise."
3. **Create (25–45s)** — Maker creates a promise with a tiny bond
   (0.0001 BNB), short clear terms, deadline at least 1 hour. Show wallet
   confirmation screen before signing; then show the confirmed transaction
   and promise ID/status `Open`.
   Narration: "The maker locks a tiny bond behind a written promise."
4. **Accept (45–60s)** — Counterparty connects, loads the promise ID,
   checks terms/bond/deadline, accepts. Show status changing to `Active`.
   Narration: "The counterparty accepts on-chain. Now the bond can only
   settle one way or the other."
5. **Confirm (60–80s)** — Counterparty confirms fulfilment
   (`confirmKept`). Show status `Kept`, maker reputation `kept` increasing,
   and maker `credits` balance inside the contract.
   Narration: "Promise kept. The bond is credited to the maker inside the
   contract."
6. **Withdraw (80–100s)** — Maker presses **Withdraw** (`withdraw()`).
   Show the withdrawal transaction receipt and wallet balance change.
   Narration: "The maker withdraws. The bond is back in the wallet."
7. **Close (100–120s)** — Show distinct Agent ID count and reputation
   lookup. State the honest limits again in one line.
   Narration: "Kept or broken, the record stays with your .ai name. Tiny
   bond, trusted counterparty only."

## Evidence to capture while recording

- Promise ID, create/accept/confirm/withdraw transaction hashes.
- Before/after `distinctAgentCount` and maker reputation counters.
- Contract address and Chain ID 56 visible at least once.
- Do not show seed phrases, private keys, pairing codes, API keys, or
  unrelated wallet balances. Blur notifications.

## Do not claim

- Do not claim 30 holders, traction, revenue, or a prize unless verified
  on-chain / officially announced.
- Do not claim BscScan source verification until BscScan actually shows it;
  Sourcify exact-match is the current verified status.
- Do not present testnet, local tests, or this script as a completed
  mainnet demo.
