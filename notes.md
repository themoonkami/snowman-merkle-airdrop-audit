# FINDINGS

## CRITICAL

### C-1

- **Issue** `Snowman::mintSnowman()` has no access control whatsoever — any address can call it directly, bypassing the entire stake-to-claim flow, and mint unlimited NFTs for free (unbounded `amount`, arbitrary `receiver`). Reinforced by an unused `SM__NotAllowed()` error suggesting a gate was intended but never wired in.

- **Test:** For this, i should write a test that shows an attacker who does not go through the proper route being able to claim nfts. Done via `TestSnowman::testUnauthorizedMintBypassesStakeToClaimFlow()`

- **Invariant** Total supply of `Snowman` should only increase via calls originating from `SnowmanAirdrop`. Random sequences of direct `mintSnowman` calls from arbitrary addresses should never succeed unless routed through the airdrop contract. Breaks at `InvariantMintAccessControl::invariant_supplyOnlyGrowsViaLegitimateClaims()`


### C-2

- **Issue** Missing double-claim check in `SnowmanAirdrop::claimSnowman()` — `s_hasClaimedSnowman` is written after a successful claim but never checked before one, so a user can rebuild their balance back to their original snapshot amount and reuse the same valid Merkle proof/signature to claim repeatedly, extracting unbounded extra NFTs.

- **Test:** For this, I should a test that a user can claim as many times as they want, provided they hold the same number of snow tokens, gotten by buySnow. Done via `TestSnowmanAirdrop::testDoubleClaimExploit()`

- **Invariant** `SnowmanAirdrop` + `Snow` No address should ever hold more Snowman NFTs than one snapshot allocation's worth. Random sequences of `claimSnowman`, `buySnow`, `earnSnow` should never let any address's `nft.balanceOf(addr)` exceed what a single legitimate claim would produce. Breaks at `InvariantDoubleClaim::invariant_noClaimantExceedsOneNFT()`.

## HIGH

### H-1

- **Issue:** Global `Snow::s_earnTimer` (single `uint256` instead of per-user mapping) breaks the intended weekly free-farming allowance and enables griefing DoS — any successful call resets the timer for everyone, locking out all other users for a week

- **Test:** For this, I should write a test that allows one user earn and reset the timer. then allow another user to try earn and show that it fails. Done via `TestSnow::testGlobalEarnTimerBlocksOtherUsers()`

- **Invariant** A user who has never called `Snow::earnSnow()` before should never have their first attempt blocked. Random sequences of multiple users calling `earnSnow`/`buySnow` in varying order/timing should never revert a genuinely first-time caller. Breaks at `InvariantEarnTimer::invariant_firstTimeCallersNeverBlocked`

### H-2

- **Issue:** Live-balance leaf/digest reconstruction (`SnowmanAirdrop::i_snow.balanceOf(receiver)` read fresh instead of using the snapshotted amount) causes both Merkle proof verification and signature verification to fail for legitimate users whose balance has changed since the snapshot — locking honest claimants out

- **Test:** For this, show that a user (one of those named in the test file) whose current balance is different from snapshot balance cannot claim the equivalent of their snapshot balance because the contract verifies using current balance. Done via `TestSnowmanAirdrop::testBalanceChangeLocksOutLegitimateClaimant()`

## INFORMATIONAL

- **Informational:** `Snow::collectFee()` uses raw `.transfer()` instead of `.safeTransfer()`, despite `SafeERC20` already being imported and used elsewhere in the contract.

- **Informational:** `SnowmanAirdrop::SnowmanClaimedSuccessfully` event has no indexed parameters, unlike other events in the codebase.

- **Informational:** `SnowmanAirdrop::s_claimers` array declared but never used anywhere in the contract

**Totals: 2 Critical, 2 High, 3 Informational**

Traced and  ruled out two dead ends along the way — reentrancy in `collectFee()` (neutralized by `onlyCollector`) and the `ECDSA.tryRecover` discarded-error-value question (neutralized by the earlier zero-address check).

For fuzz tests, we take all the functions that allow inputs and feed them random figures & sequences to see if anything breaks. They can be divided into stateless and stateful


### Category 1 — Stateful / Invariant Fuzzing

- **Invariant on `SnowmanAirdrop` + `Snow`:** *"No address should ever hold more Snowman NFTs than one snapshot allocation's worth."* Random sequences of `claimSnowman`, `buySnow`, `earnSnow` should never let any address's `nft.balanceOf(addr)` exceed what a single legitimate claim would produce. Breaks at `InvariantDoubleClaim::invariant_noClaimantExceedsOneNFT()`.

- **Invariant on `Snowman`:** *"Snowman's total supply should only increase via calls originating from `SnowmanAirdrop`."* Random sequences of direct `mintSnowman` calls from arbitrary addresses should never succeed unless routed through the airdrop contract. Breaks at `InvariantMintAccessControl::invariant_supplyOnlyGrowsViaLegitimateClaims()`

- **Invariant on `Snow`:** *"A user who has never called `earnSnow()` before should never have their first attempt blocked."* Random sequences of multiple users calling `earnSnow`/`buySnow` in varying order/timing should never revert a genuinely first-time caller. Breaks at `InvariantEarnTimer::invariant_firstTimeCallersNeverBlocked`


