// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {PriceConverter} from "./../libraries/PriceConverter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/v0.8/interfaces/AggregatorV3Interface.sol";

error FundMe__NotTheOwner();
error FundMe__NotEnoughUsdAmount();

contract FundMe {
    using PriceConverter for uint256;

    event NewDonation(address _funder, uint256 _amount);

    uint256 private constant MINIMUM_USD = 10;
    address private immutable OWNER;
    AggregatorV3Interface priceFeed;

    address[] private funders;
    mapping(address funder => uint256 amountFunded)
        private funderToAmountFunded;
    mapping(address funder => bool existence) private existingFunders;

    constructor(address _networkPriceFeedAddress) {
        OWNER = msg.sender;
        priceFeed = AggregatorV3Interface(_networkPriceFeedAddress);
    }

    function getDataFeedVersion() public view returns (uint256) {
        return priceFeed.version();
    }

    function fund() public payable {
        if (msg.value < MINIMUM_USD.getUsdToWeiConversion(priceFeed)) {
            revert FundMe__NotEnoughUsdAmount();
        }
        address funder = msg.sender;
        // Vérifier si le montant donné est supérieur ou égal au minimum requis
        // Si le donateur existe déà
        if (existingFunders[funder]) {
            // Incrémenter le montant du donateur
            funderToAmountFunded[funder] += msg.value;
        } else {
            // Ajouter le donateur dans la liste des donateurs
            funders.push(funder);
            // Incrémenter le montant du donateur
            funderToAmountFunded[funder] = msg.value;
            existingFunders[funder] = true;
        }

        emit NewDonation(funder, msg.value);
    }

    /**
     * @notice Gas optimisation withdraw
     */
    function cheaperWithdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        uint256 fundersCount = getFundersCount();

        // Réinitialiser l'état du contrat
        for (uint256 i; i < fundersCount; i++) {
            address funder = funders[i];

            funderToAmountFunded[funder] = 0;
            existingFunders[funder] = false;
        }

        funders = new address[](0);

        (bool success, ) = msg.sender.call{value: balance}("");
        require(success, "Withdraw failed");
    }

    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;

        // Réinitialiser l'état du contrat
        for (uint256 i; i < funders.length; i++) {
            address funder = funders[i];

            funderToAmountFunded[funder] = 0;
            existingFunders[funder] = false;
        }

        funders = new address[](0);

        (bool success, ) = msg.sender.call{value: balance}("");
        require(success, "Withdraw failed");
    }

    function _onlyOwner() internal view {
        if (msg.sender != OWNER) {
            revert FundMe__NotTheOwner();
        }
    }

    modifier onlyOwner() {
        _onlyOwner();
        _;
    }

    /**
     * Getters
     */

    function getMinimumUsdValue() public pure returns (uint256) {
        return MINIMUM_USD;
    }

    function getOwner() public view returns (address) {
        return OWNER;
    }

    function getFunder(uint256 index) public view returns (address) {
        return funders[index];
    }

    function getFunderAmountFunded(
        address funder
    ) public view returns (uint256) {
        return funderToAmountFunded[funder];
    }

    function getFundersCount() public view returns (uint256) {
        return funders.length;
    }
}
