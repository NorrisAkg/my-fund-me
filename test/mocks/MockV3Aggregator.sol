// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {MockV3Aggregator} from "@chainlink/contracts/v0.8/tests/MockV3Aggregator.sol";

/**
 * @title MockV3Aggregator
 * @notice Based on the FluxAggregator contract
 * @notice Use this contract when you need to test
 * other contract's ability to read data from an
 * aggregator contract, but how the aggregator got
 * its answer is unimportant
 */
contract AggregatorV3Mock is MockV3Aggregator(8, 3220e8) {

}
