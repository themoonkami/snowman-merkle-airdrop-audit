```
██╗  ██╗ █████╗ ███╗   ███╗██╗
██║ ██╔╝██╔══██╗████╗ ████║██║
█████╔╝ ███████║██╔████╔██║██║
██╔═██╗ ██╔══██║██║╚██╔╝██║██║
██║  ██╗██║  ██║██║ ╚═╝ ██║██║
╚═╝  ╚═╝╚═╝  ╚═╝╚═╝     ╚═╝╚═╝
```

# Snowman Merkle Airdrop — Security Audit

Personal audit of the [CodeHawks Snowman Merkle Airdrop contest](https://codehawks.cyfrin.io/), by [@themoonkami](https://x.com/themoonkami) completed as practice while working through Cyfrin Updraft's Advanced Foundry course.

## Result

Identified 2 of 3 valid High/Medium severity vulnerabilities, plus two additional valid Low findings — 4 of 5 total submissions judged valid.

| # | Finding | Severity |
|---|---------|----------|
| 1 | `Snowman::mintSnowman()` has no access control, allowing any address to mint unlimited NFTs for free | High |
| 2 | `SnowmanAirdrop::claimSnowman()` reconstructs the Merkle leaf/signature digest from live balance instead of the snapshotted amount, locking out legitimate claimants | Medium |
| 3 | `SnowmanAirdrop::claimSnowman()` does not check `s_hasClaimedSnowman` before minting, allowing repeated claims against the same allocation | Low |
| 4 | Global `Snow::s_earnTimer` allows any user to block another user's first-ever free `earnSnow()` claim | Low |

![a photo of the codehawks result submission showing valid findings](codehawks-results.png)


## Approach

For every function in scope, I applied a simple three-question framework:
1. **Who** can call this function, and what permissions gate it?
2. **Why** would someone want to manipulate it? What reward do they get if it works in their favour?
3. **How** would they actually get there. Through what sequence of calls?

This allowed me trace full user flows end-to-end across `Snow.sol`, `Snowman.sol`, and `SnowmanAirdrop.sol`, rather than reviewing each contract in isolation.

## Testing

Beyond manual review, each major finding is backed by:
- A hand-written Foundry unit test isolating the exact exploit
- Stateful invariant fuzzing (via custom handler contracts) that independently discovers and auto-shrinks a minimal reproduction

See [`test/`](./test) for the full test suite, [`test/handler/`](./test/handler) for fuzzing handlers, and [`test/stateful/`](./test/stateful) for invariant tests.

See [`FINDINGS.md`](./FINDINGS.md) for full writeups.

---

## About the Protocol


![snowman image](snowman.png)

- **`Snow.sol`**

  The `Snow` contract is an `ERC20` token that automatically makes one eligible to claim a `Snowman NFT`.

  The `Snow` token is staked in the `SnowmanAirdrop` contract, and the staker receives `Snowman` NFTs in the value of how many `Snow` tokens they own.

  The `Snow` token can either be earned for free once a week, or bought at any time, up until `::FARMING_DURATION` is over.

  The `Snow` token can be bought with either `WETH` or native `ETH`.

- **`Snowman.sol`**

  The `Snowman` contract is an `ERC721` contract that utilizes `Base64` encoding to achieve total on-chain storage.

  Stakers of the Snow token receive this NFT.

- **`SnowmanAirdrop.sol`**

  The `SnowmanAirdrop` contract utilizes a `Merkle` tree implementation for a more efficient airdrop system.

  Recipients can either claim a `Snowman` NFT themselves, or have someone claim on their behalf using the recipient's `v`, `r`, `s` signatures.

  Recipients stake their `Snow` tokens and receive `Snowman` NFTs equal to their `Snow` balance in return.


### Scope
```
src/
├── Snow.sol
├── Snowman.sol
└── SnowmanAirdrop.sol

script/
├── GenerateInput.s.sol
├── Helper.s.sol
├── SnowMerkle.s.sol
└── flakes/
    ├── input.json
    └── output.json
```

### Set-up

```bash
git clone https://github.com/themoonkami/snowman-merkle-airdrop-audit.git
cd snowman-merkle-airdrop audit
git submodule update --init --recursive
forge build
forge test
```