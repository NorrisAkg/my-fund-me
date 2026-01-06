// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console} from "forge-std/Script.sol";
import {AggregatorV3Mock} from "./../test/mocks/MockV3Aggregator.sol";

// import {FundMe} from "@/contracts/FundMe.sol";

contract HelperConfig is Script {
    uint256 constant MAINNET_CHAIN_ID = 1;
    uint256 constant SEPOLIA_SEPOLIA_ID = 11155111;
    address constant SEPOLIA_ETH_USD_PRICE_FEED_ADDRESSS =
        0x694AA1769357215DE4FAC081bf1f309aDC325306;
    address constant MAINNET_ETH_USD_PRICE_FEED_ADDRESSS =
        0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419;

    struct NetworkConfig {
        address ethUsdPriceFeed;
    }

    NetworkConfig public activeNetworkConfig;

    function run() external {}

    constructor() {
        setNetworkConfig();
    }

    function setNetworkConfig() internal {
        if (block.chainid == MAINNET_CHAIN_ID) {
            activeNetworkConfig = getMainnetConfig();
        } else if (block.chainid == SEPOLIA_SEPOLIA_ID) {
            activeNetworkConfig = getSepoliaConfig();
        } else {
            activeNetworkConfig = getorCreateAnvilConfig();
        }
    }

    function getMainnetConfig() internal pure returns (NetworkConfig memory) {
        NetworkConfig memory mainnetConfig = NetworkConfig({
            ethUsdPriceFeed: MAINNET_ETH_USD_PRICE_FEED_ADDRESSS
        });

        return mainnetConfig;
    }

    function getSepoliaConfig() internal pure returns (NetworkConfig memory) {
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            ethUsdPriceFeed: SEPOLIA_ETH_USD_PRICE_FEED_ADDRESSS
        });

        return sepoliaConfig;
    }

    function getorCreateAnvilConfig() internal returns (NetworkConfig memory) {
        // if (activeNetworkConfig.ethUsdPriceFeed == address(0)) {
        //     console.log("Herre we gooooooooooooooooo");
        //     return activeNetworkConfig;
        // }
        // 1. Déployer le contrat fictif de l'aggrégateur
        vm.startBroadcast();
        AggregatorV3Mock mockPriceFeed = new AggregatorV3Mock();
        vm.stopBroadcast();

        // 2. Retourner la configuration
        NetworkConfig memory anvilConfig = NetworkConfig({
            ethUsdPriceFeed: address(mockPriceFeed)
        });

        return anvilConfig;
    }
}
