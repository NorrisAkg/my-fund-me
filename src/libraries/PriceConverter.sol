// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {AggregatorV3Interface} from "@chainlink/contracts/v0.8/interfaces/AggregatorV3Interface.sol";

library PriceConverter {
    /// @notice Convert the usd amount to wei
    /// @param usdAmount USD amount
    /// @return equivalence wei value
    function getUsdToWeiConversion(
        uint256 usdAmount,
        AggregatorV3Interface priceFeed
    ) public view returns (uint256) {
        // Récupérer le nombre de décimals
        uint8 decimals = priceFeed.decimals();
        // Récupérer la valeur actuelle de l'ether en dollars
        (, int256 answer, , , ) = priceFeed.latestRoundData();
        require(answer > 0, "Invalid ETH price");

        // casting to 'uint256' is safe because latestRoundData returns int256 that must be > 0
        // forge-lint: disable-next-line(unsafe-typecast)
        uint256 ethUsdPrice = uint256(answer); // Prix d'un Eher en dollars

        // Convertir le montant en dollars fourni en wei
        uint256 usdAmountInwei = (usdAmount * 10 ** decimals * 1e18) /
            ethUsdPrice;

        // Retourner la valeur en wei
        return uint256(usdAmountInwei);
    }
}
