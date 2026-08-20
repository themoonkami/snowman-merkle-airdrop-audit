# Findings

Full writeup for the [Snowman Merkle Airdrop](https://codehawks.cyfrin.io/) audit. Each finding includes root cause, proof of concept, and recommended mitigation.

---

## [H-01] `Snowman::mintSnowman()` has no access control, allowing any address to mint unlimited NFTs for free

**Severity:** High

### Description

`Snowman::mintSnowman()` is intended to be the sole minting entry point, reachable only through `SnowmanAirdrop::claimSnowman()` after an address has passed both Merkle proof verification and EIP-712 signature verification. The function has no access control whatsoever — no modifier, no `onlyOwner` check, no restriction tying the caller to `SnowmanAirdrop`. Any address can call it directly with an arbitrary `receiver` and unbounded `amount`, minting NFTs for free with zero relationship to eligibility, Snow token ownership, or the Merkle allowlist.

An unused `SM__NotAllowed()` error declared elsewhere in the contract suggests an access-control gate was intended during development but never wired into this function.

```solidity
function mintSnowman(address receiver, uint256 amount) external {
    // no access control - any address can call this directly
    for (uint256 i = 0; i < amount; i++) {
        _safeMint(receiver, s_TokenCounter);
        emit SnowmanMinted(receiver, s_TokenCounter);
        s_TokenCounter++;
    }
}
```

### Impact

- Complete, unbounded bypass of the intended stake-to-claim flow.
- Undermines the integrity of the entire NFT collection's supply and distribution.

### Proof of Concept

`test/TestSnowman.t.sol::testUnauthorizedMintBypassesStakeToClaimFlow`

```solidity
function testUnauthorizedMintBypassesStakeToClaimFlow() public {
    address attacker = makeAddr("attacker");

    vm.prank(attacker);
    nft.mintSnowman(attacker, 100);

    assert(nft.balanceOf(attacker) == 100);
    assert(nft.getTokenCounter() == 100);
}
```

Additionally confirmed via stateful invariant fuzzing (`test/stateful/InvariantMintAccessControl.t.sol::invariant_supplyOnlyGrowsViaLegitimateClaims`) — Foundry's fuzzer shrunk the exploit to a single call to `mintSnowman()`.

### Recommended Mitigation

```diff
+ address private s_airdropContract;
+ bool private s_airdropContractSet;
+ error SM__AirdropAlreadySet();

+ modifier onlyAirdrop() {
+     if (msg.sender != s_airdropContract) revert SM__NotAllowed();
+     _;
+ }

+ function setAirdropContract(address _airdropContract) external onlyOwner {
+     if (s_airdropContractSet) revert SM__AirdropAlreadySet();
+     s_airdropContract = _airdropContract;
+     s_airdropContractSet = true;
+ }

- function mintSnowman(address receiver, uint256 amount) external {
+ function mintSnowman(address receiver, uint256 amount) external onlyAirdrop {
```

---

## [M-01] `SnowmanAirdrop::claimSnowman()` reconstructs the Merkle leaf and signature digest from live balance instead of the snapshotted amount

**Severity:** Medium

### Description

`claimSnowman()` reconstructs both the signature digest (`getMessageHash()`) and the Merkle leaf using `i_snow.balanceOf(receiver)`, read live at call time, rather than the fixed amount used to originally build the Merkle tree. Any balance change between snapshot and claim — including ordinary use of `buySnow()` or `earnSnow()` — causes the freshly computed leaf/digest to no longer match the claimant's original proof/signature, permanently locking them out.

```solidity
uint256 amount = i_snow.balanceOf(receiver); // live balance, not the snapshotted allocation
bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(receiver, amount))));
```

### Impact

- Legitimately allocated claimants can be permanently denied their allocation through entirely ordinary use of the protocol.
- No attacker or adversarial action required.

### Proof of Concept

`test/TestSnowmanAirdrop.t.sol::testBalanceChangeLocksOutLegitimateClaimant`

```solidity
function testBalanceChangeLocksOutLegitimateClaimant() public {
    vm.warp(block.timestamp + 1 weeks);
    vm.prank(alice);
    snow.earnSnow(); // balance diverges from snapshot

    vm.prank(alice);
    snow.approve(address(airdrop), type(uint256).max);

    bytes32 alDigest = airdrop.getMessageHash(alice);
    (uint8 alV, bytes32 alR, bytes32 alS) = vm.sign(alKey, alDigest);

    vm.prank(satoshi);
    vm.expectRevert(SnowmanAirdrop.SA__InvalidProof.selector);
    airdrop.claimSnowman(alice, AL_PROOF, alV, alR, alS);

    assert(nft.balanceOf(alice) == 0);
}
```

### Recommended Mitigation

Store each claimant's snapshotted allocation in a fixed mapping at deployment, and read from that mapping instead of live balance in both `claimSnowman()` and `getMessageHash()`.

---

## [L-01] `SnowmanAirdrop::claimSnowman()` does not check `s_hasClaimedSnowman` before minting

**Severity:** Low (submitted as Critical — root cause and exploit path confirmed valid; downgraded on judging)

### Description

`s_hasClaimedSnowman[receiver]` is written to `true` after a successful claim but never checked before processing one. An attacker can restore their Snow balance to their original snapshot amount via `buySnow()`, sign a fresh message, and reuse their original, unchanged Merkle proof to claim repeatedly.

### Impact

- Unbounded additional NFT claims beyond a single legitimate allocation, at the cost of the `buySnow()` fee per repetition.

### Proof of Concept

`test/TestSnowmanAirdrop.t.sol::testDoubleClaimExploit`

Additionally confirmed via stateful invariant fuzzing (`test/stateful/InvariantDoubleClaim.t.sol::invariant_noClaimantExceedsOneNFT`) — Foundry's fuzzer shrunk the exploit to 3 calls: claim, rebuy snapshot amount, claim again.

### Recommended Mitigation

```diff
+ error SA__AlreadyClaimed();

  function claimSnowman(...) external nonReentrant {
+     if (s_hasClaimedSnowman[receiver]) revert SA__AlreadyClaimed();
      ...
```

---

## [L-02] Global `Snow::s_earnTimer` allows any user to block another user's first-ever free `earnSnow()` claim

**Severity:** Low (submitted as High — root cause and exploit path confirmed valid; downgraded on judging)

### Description

`s_earnTimer` is a single global `uint256` rather than a per-address mapping. Any successful call to `earnSnow()` or `buySnow()` resets this shared variable, blocking every other address — including genuine first-time callers — for a full week.

### Impact

- The free-farming mechanic cannot function as a per-user weekly allowance for more than one address at a time, even under honest use.
- Trivially and cheaply griefable across the entire 12-week farming period.

### Proof of Concept

`test/TestSnow.t.sol::testGlobalEarnTimerBlocksOtherUsers`

Additionally confirmed via stateful invariant fuzzing (`test/stateful/InvariantEarnTimer.t.sol::invariant_firstTimeCallersNeverBlocked`) — Foundry's fuzzer shrunk the exploit to 2 calls.

### Recommended Mitigation

```diff
- uint256 private s_earnTimer;
+ mapping(address => uint256) private s_earnTimer;
```

---

## [I-01] `Snow::collectFee()` uses raw `.transfer()` instead of `.safeTransfer()`

**Severity:** Informational

### Description

`Snow.sol` declares `using SafeERC20 for IERC20;` and uses `safeTransferFrom` elsewhere in the codebase, but `collectFee()` calls the raw, unwrapped `.transfer()`:

```solidity
i_weth.transfer(s_collector, collection);
```

Since `i_weth` is fixed to a well-behaved WETH implementation with no setter to change it post-deployment, this does not currently expose an exploitable path, but is inconsistent with the rest of the codebase's `SafeERC20` usage. Independently flagged by Foundry's own linter (`warning[erc20-unchecked-transfer]`).

### Recommended Mitigation

```diff
- i_weth.transfer(s_collector, collection);
+ i_weth.safeTransfer(s_collector, collection);
```

---

## [I-02] `SnowmanAirdrop::SnowmanClaimedSuccessfully` event has no indexed parameters

**Severity:** Informational

### Description

```solidity
event SnowmanClaimedSuccessfully(address receiver, uint256 amount);
```

Every other event in the codebase (`SnowBought`, `SnowEarned`, `SnowmanMinted`) indexes its address parameter. This is the sole exception, limiting off-chain indexers and frontends from efficiently filtering claim events by `receiver`.

### Recommended Mitigation

```diff
- event SnowmanClaimedSuccessfully(address receiver, uint256 amount);
+ event SnowmanClaimedSuccessfully(address indexed receiver, uint256 amount);
```

---

## [I-03] `SnowmanAirdrop::s_claimers` array declared but never used

**Severity:** Informational

### Description

```solidity
address[] private s_claimers; // array to store addresses of claimers
```

Declared with a clear intended purpose but never written to or read from anywhere in the contract. Increases deployment size for no functional benefit; may indicate an incomplete feature (e.g., on-chain claimant enumeration) that was planned but not implemented.

### Recommended Mitigation

```diff
- address[] private s_claimers; // array to store addresses of claimers
```

---