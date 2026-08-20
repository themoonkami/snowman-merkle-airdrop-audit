// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {Snow} from "../../../src/Snow.sol";
import {Snowman} from "../../../src/Snowman.sol";
import {SnowmanAirdrop} from "../../../src/SnowmanAirdrop.sol";
import {Helper} from "../../../script/Helper.s.sol";
import {ClaimHandler} from "../handler/ClaimHandler.sol";

contract InvariantDoubleClaim is StdInvariant, Test {
    Snow snow;
    Snowman nft;
    SnowmanAirdrop airdrop;
    Helper deployer;
    ClaimHandler handler;

    function setUp() public {
        deployer = new Helper();
        (airdrop, snow, nft, ) = deployer.run();

        handler = new ClaimHandler(airdrop, snow, nft);

        targetContract(address(handler));
    }

    function invariant_noClaimantExceedsOneNFT() public view {
        for (uint256 i = 0; i < 5; i++) {
            address claimant = handler.getClaimant(i);
            assertLe(
                nft.balanceOf(claimant),
                1,
                "Claimant holds more Snowman NFTs than their single legitimate allocation"
            );
        }
    }
}