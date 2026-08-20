// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Snow} from "../../src/Snow.sol";
import {Snowman} from "../../src/Snowman.sol";
import {SnowmanAirdrop} from "../../src/SnowmanAirdrop.sol";

contract ClaimHandler is Test {
    Snow snow;
    Snowman nft;
    SnowmanAirdrop airdrop;

    // Proofs — copied directly from TestSnowmanAirdrop.t.sol
    bytes32[] AL_PROOF;
    bytes32[] BOB_PROOF;
    bytes32[] CL_PROOF;
    bytes32[] DAN_PROOF;
    bytes32[] ELI_PROOF;

    address[5] claimants;
    uint256[5] claimantKeys;
    uint256 public legitimateMintCount;

    constructor(SnowmanAirdrop _airdrop, Snow _snow, Snowman _nft) {
        airdrop = _airdrop;
        snow = _snow;
        nft = _nft;

        AL_PROOF = [
            bytes32(0xf99782cec890699d4947528f9884acaca174602bb028a66d0870534acf241c52),
            bytes32(0xbc5a8a0aad4a65155abf53bb707aa6d66b11b220ecb672f7832c05613dba82af),
            bytes32(0x971653456742d62534a5d7594745c292dda6a75c69c43a6a6249523f26e0cac1)
        ];
        BOB_PROOF = [
            bytes32(0x51c4b9a3cc313d7d7325f2d5d9e782a5a484e56a38947ab7eea7297ec86ff138),
            bytes32(0xbc5a8a0aad4a65155abf53bb707aa6d66b11b220ecb672f7832c05613dba82af),
            bytes32(0x971653456742d62534a5d7594745c292dda6a75c69c43a6a6249523f26e0cac1)
        ];
        CL_PROOF = [
            bytes32(0x0065f7c9c934093ee1c4d51b77e77ad69d1c21351298d21cc720df18a39412f5),
            bytes32(0xe4f70a2d0da3e6c29810b3eb84deeae82d06479d602b0e64225458c968f98cc1),
            bytes32(0x971653456742d62534a5d7594745c292dda6a75c69c43a6a6249523f26e0cac1)
        ];
        DAN_PROOF = [
            bytes32(0xc7c84a70b50ff4103e9a8b3a716b446a138a507fc1b65ebdfae38439e52b2612),
            bytes32(0xe4f70a2d0da3e6c29810b3eb84deeae82d06479d602b0e64225458c968f98cc1),
            bytes32(0x971653456742d62534a5d7594745c292dda6a75c69c43a6a6249523f26e0cac1)
        ];
        ELI_PROOF = [
            bytes32(0x0000000000000000000000000000000000000000000000000000000000000000),
            bytes32(0x0000000000000000000000000000000000000000000000000000000000000000),
            bytes32(0xd7ed3892547c15a926b49d400e13fefe2c9f08de658f08b09925d5790383e978)
        ];

        (claimants[0], claimantKeys[0]) = makeAddrAndKey("alice");
        (claimants[1], claimantKeys[1]) = makeAddrAndKey("bob");
        (claimants[2], claimantKeys[2]) = makeAddrAndKey("clara");
        (claimants[3], claimantKeys[3]) = makeAddrAndKey("dan");
        (claimants[4], claimantKeys[4]) = makeAddrAndKey("eli");
    }

    function _getProof(uint256 index) internal view returns (bytes32[] memory) {
        if (index == 0) return AL_PROOF;
        if (index == 1) return BOB_PROOF;
        if (index == 2) return CL_PROOF;
        if (index == 3) return DAN_PROOF;
        return ELI_PROOF;
    }

    // Fuzzer picks which of the 5 claimants, rebuys their snapshot amount (1)
    function rebuySnapshotAmount(uint256 claimantSeed) public {
        uint256 index = claimantSeed % 5;
        address claimant = claimants[index];

        uint256 fee = snow.s_buyFee(); // amount = 1, so fee * 1 = fee
        deal(claimant, fee);

        vm.prank(claimant);
        snow.buySnow{value: fee}(1);
    }

    // Fuzzer picks which of the 5 claimants, attempts a claim with a FRESH signature + their FIXED proof

    function attemptClaim(uint256 claimantSeed) public {
        uint256 index = claimantSeed % 5;
        address claimant = claimants[index];

        vm.prank(claimant);
        snow.approve(address(airdrop), type(uint256).max);

        try airdrop.getMessageHash(claimant) returns (bytes32 digest) {
            (uint8 v, bytes32 r, bytes32 s) = vm.sign(claimantKeys[index], digest);

            vm.prank(claimant);
            try airdrop.claimSnowman(claimant, _getProof(index), v, r, s) {
                legitimateMintCount++;
            } catch {}
        } catch {}
    }

        function attemptDirectMint(address randomReceiver, uint256 amount) public {
        amount = amount % 10; // keep bounded, avoid gas issues
        try nft.mintSnowman(randomReceiver, amount) {} catch {}
    }

    function getClaimant(uint256 index) public view returns (address) {
        return claimants[index];
    }
}