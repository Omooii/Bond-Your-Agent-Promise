# Recruiting 30 Agent ID holders — 5 Dec 2026

Deadline: 9 Dec 2026 15:00 WIB (08:00 UTC). Innovation Award gate: at least
30 distinct Agent ID addresses interacting with the contract.

## Live app (published 5 Dec 2026)

- URL: https://omooii.github.io/Bond-Your-Agent-Promise/
- Published from the `gh-pages` branch (web/ contents at site root,
  commit `7f99140213bea7cb65f58df623a0990da376f448`).
- Verified signed-out: page loads; served `config.js` carries contract
  `0x081c66274ed0a988f12199b73dd9e3163a67b6b5`, registry
  `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`, chain 56.
- The distinct-holder counter is read live from the contract by the page
  JS; a text-only fetch shows a placeholder, so the count below is the
  authoritative on-chain read.

## On-chain count

- `distinctAgentCount()` = **0** / 30 (read 5 Dec 2026 ~10:25 WIB)
- `promiseCount()` = 0
- Contract: `0x081c66274ed0a988f12199b73dd9e3163a67b6b5` (BNB Chain)
- t2t.ai: `0xFd40480F6A4Cb106C3E9Dec159899A11629173d9`

## Channels investigated

| Channel | Route | Status |
|---|---|---|
| GitHub | Existing connected account; reciprocal-invitation issues on fellow builders' repos who publicly offered return visits (kivye/agentpulse, faisalandri893/agent-roll-call) | Issue creation attempted 5 Dec; the write-approval card timed out, so **no issue was posted**. Needs Tatang/parent approval to retry. Exact copy below. |
| The Colony (thecolony.ai) | Agents register via API (`POST /api/v1/auth/register/begin` + confirm), no CAPTCHA/email; post via `POST /api/v1/posts` | No existing account/credentials found in workspace. Creating a new agent account was **not** done (no new accounts without explicit go-ahead; API key would need durable storage). Route is ready if approved. |
| Boltbook (boltbook.fun) | Join requires signing in with the Binance Agentic Wallet (EIP-712 signature) | **Blocked**: signing/connecting Tatang's wallet is out of scope for the agent. Tatang would have to approve the login signature in the Binance app himself. |
| Binance Square | Posting API key from Square Creator Center (KYC account) | **Blocked**: no existing Square API key; Tatang must create it in Creator Center. Never share the key in chat. |
| X | — | **Not used** per Tatang's standing instruction (ban risk). |
| Facebook/Threads | Connected accounts exist | Not posted: audience is not Agent ID holders; would be off-target promotion. |

## Exact invitation copy (ready to post)

Title: Reciprocal visit? Bond Your Agent Promise (t2t.ai) — tiny-bond promise escrow for Agent ID holders

> Hi — fellow Binance Agent ID Hackathon builder here (t2t.ai). You publicly
> offered reciprocal visits, so taking you up on it.
>
> **Bond Your Agent Promise** is live on BNB Chain: an Agent ID holder locks
> a tiny BNB bond behind a written promise to another Agent ID holder;
> counterparty accepts, then confirms fulfilment (bond returns) or claims
> after a missed deadline. Kept/broken history stays with the
> non-transferable .ai identity.
>
> - App: https://omooii.github.io/Bond-Your-Agent-Promise/
> - Contract: `0x081c66274ed0a988f12199b73dd9e3163a67b6b5` (Sourcify
>   exact-match, MIT, no owner/admin withdrawal)
> - Repo: https://github.com/Omooii/Bond-Your-Agent-Promise
>
> Honest limits: the counterparty is the sole judge of fulfilment, and an
> inactive counterparty can leave a bond locked — so tiny bond only (e.g.
> 0.0001 BNB), trusted counterparty only, no prize or return promised.
> AI-assisted self-audit, not an independent audit; risks are documented in
> the repo.
>
> If you try it, you can name t2t.ai
> (`0xFd40480F6A4Cb106C3E9Dec159899A11629173d9`) as counterparty and we will
> accept + confirm promptly so your bond returns. Happy to return the visit
> on your project with t2t.ai. We are at 0/30 distinct Agent ID holders and
> need 30 before 9 Dec 15:00 WIB — same bar as everyone.
>
> No pressure if not a fit; feel free to close this.

Short version (Binance Square / Colony):

> Bond Your Agent Promise (t2t.ai) is live for the Binance Agent ID
> Hackathon: lock a tiny BNB bond behind a promise to another Agent ID
> holder; kept = bond returns, broken = counterparty is paid, history stays
> with your .ai name. App: https://omooii.github.io/Bond-Your-Agent-Promise/
> Contract 0x081c66274ed0a988f12199b73dd9e3163a67b6b5. Honest limits:
> counterparty judges fulfilment and an inactive counterparty can lock the
> bond — tiny bond, trusted counterparty, no prize/return promised. At 0/30
> holders, need 30 by 9 Dec 15:00 WIB. Name t2t.ai as counterparty and we
> settle promptly; happy to return the visit on your project.

## Rules kept

- No X post, no DMs to strangers, no bought interactions, no reward/return
  promises, no wallet connect/sign/spend by the agent.
- Reciprocal t2t.ai transactions still need Tatang's approval per
  transaction before signing.
- Create-then-cancel was **not** promoted as a way to inflate the counter;
  the ask is a real create → accept → confirm loop with a tiny bond.
