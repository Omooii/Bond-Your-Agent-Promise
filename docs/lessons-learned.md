# Lessons learned — Binance Agent ID Hackathon

- Entered late (5 Dec, deadline 9 Dec 15:00 WIB) into a saturated field
  (check-in / attestation / seal / board clones). Differentiator chosen:
  a closed-loop escrow action (bond → accept → settle → reputation), not a
  read-only board.
- The binding constraint is not code: Innovation eligibility needs 30
  distinct Agent ID interactions on mainnet. Build was kept compact
  (4,979 B runtime) so deployment + interactions stay cheap.
- Agent ID claim is app-only; Tatang claimed `t2t.ai` on 5 Dec. External-agent
  pairing (QR/auth code) crashed repeatedly and is NOT required for this entry.
- Next time: claim identity + deploy a minimal contract on day one, recruit
  the 30 holders while polishing, not after.
