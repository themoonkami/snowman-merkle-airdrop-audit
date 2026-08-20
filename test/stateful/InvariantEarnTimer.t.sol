// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {Snow} from "../../src/Snow.sol";
import {DeploySnow} from "../../script/DeploySnow.s.sol";
import {EarnTimerHandler} from "../handler/EarnTimerHandler.sol";

contract InvariantEarnTimer is StdInvariant, Test {
    Snow snow;
    DeploySnow deployer;
    EarnTimerHandler handler;

    function setUp() public {
        deployer = new DeploySnow();
        snow = deployer.run();

        handler = new EarnTimerHandler(snow);
        targetContract(address(handler));
    }

    function invariant_firstTimeCallersNeverBlocked() public view {
        assertFalse(
            handler.anyFirstAttemptWronglyReverted(),
            "A genuine first-time caller was blocked from earnSnow() due to another user's activity"
        );
    }
}