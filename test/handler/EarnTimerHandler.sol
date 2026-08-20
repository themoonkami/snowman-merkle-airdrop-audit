// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import {Snow} from "../../src/Snow.sol";

contract EarnTimerHandler is Test {
    Snow snow;

    address[] public users;
    address public timerHolder;      // whoever most recently succeeded, "holding" the global timer
    address public wronglyBlockedUser; // the first user who got blocked because of timerHolder's success
    mapping(address => bool) public hasEverSucceeded;
    mapping(address => bool) public firstAttemptWronglyReverted;

    constructor(Snow _snow) {
        snow = _snow;
        for (uint256 i = 0; i < 10; i++) {
            users.push(makeAddr(string(abi.encodePacked("earnUser", i))));
        }
    }
    function attemptEarn(uint256 userSeed) public {
        address user = users[userSeed % users.length];
        bool wasFirstAttempt = !hasEverSucceeded[user] && !firstAttemptWronglyReverted[user];

        vm.prank(user);
        try snow.earnSnow() {
            hasEverSucceeded[user] = true;
            timerHolder = user; // this user now "holds" the global timer
        } catch {
            if (wasFirstAttempt) {
                firstAttemptWronglyReverted[user] = true;
                if (wronglyBlockedUser == address(0)) {
                    wronglyBlockedUser = user; // capture only the FIRST occurrence
                }
            }
        }
    }

    function getUsersCount() public view returns (uint256) {
        return users.length;
    }

    function anyFirstAttemptWronglyReverted() public view returns (bool) {
        for (uint256 i = 0; i < users.length; i++) {
            if (firstAttemptWronglyReverted[users[i]]) return true;
        }
        return false;
    }
}