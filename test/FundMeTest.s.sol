// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "@/contracts/FundMe.sol";
import {PriceConverter} from "./../src/libraries/PriceConverter.sol";
// import {HelperConfig} from "./../script/HelperConfig.s.sol";
import {DeployFundMe} from "./../script/DeployFundme.s.sol";

// import {HelperConfig} from "./../script/HelperConfig.s.sol";

contract FundMeTest is Test {
    using PriceConverter for uint256;

    // HelperConfig networkConfig;

    // address ethUsdPriceFeed;
    address alice;
    address bob;

    FundMe internal fundMeContract;
    uint256 constant INITIAL_BALANCE = 10 ether;

    function createFakeAddress(string memory _name) private returns (address) {
        address _address = makeAddr(_name);
        vm.deal(_address, INITIAL_BALANCE);

        return _address;
    }

    function setUp() external {
        // networkConfig = HelperConfig();
        // ethUsdPriceFeed = networkConfig.activeNetworkConfig();

        alice = createFakeAddress("alice");
        bob = createFakeAddress("bob");

        DeployFundMe fundMeDeployer = new DeployFundMe();
        fundMeContract = fundMeDeployer.run();
    }

    function testPriceFeedVersionIsAccurate() external view {
        uint256 priceFeedVersion;
        if (block.chainid == 1) {
            priceFeedVersion = 6;
        } else if (block.chainid == 11155111) {
            priceFeedVersion = 4;
        } else {
            priceFeedVersion = 0;
        }
        vm.assertEq(fundMeContract.getDataFeedVersion(), priceFeedVersion);
    }

    function testFundFailsWithoutEnoughEth() external {
        uint256 minimumUsd = fundMeContract.getMinimumUsdValue();
        // uint256 minimumWei = minimumUsd.getUsdToWeiConversion();
        console.log("minimum usd", minimumUsd);
        console.log("alice address ***********************", alice);
        console.log("alice balance", alice.balance);
        vm.prank(alice);
        vm.expectRevert();
        fundMeContract.fund{value: 3000000000000000}();
    }

    function testFundSuccessWithOneFunder() external {
        // Arrange
        vm.prank(alice);
        uint256 sendValue = 0.1 ether;

        // Act
        fundMeContract.fund{value: sendValue}();

        // Assert
        vm.assertEq(fundMeContract.getFunder(0), alice);
        // vm.expectEmit(alice, sendValue);
    }

    function testWithdrawFailsIfNotOwner() external {
        // Arrange
        vm.prank(bob);
        uint256 sendValue = 0.1 ether;
        fundMeContract.fund{value: sendValue}();

        // Assert
        vm.expectRevert();

        // Act
        fundMeContract.withdraw();
    }

    function testWithDrawWithOnlyOneFunder() external {
        // Arrange
        // vm.prank(bob);
        // uint256 sendValue = 0.1 ether;
        uint256 initialOwnerBalance = fundMeContract.getOwner().balance;
        uint256 initialFundMeBalance = address(fundMeContract).balance;
        // fundMeContract.fund{value: sendValue}();

        // Act
        vm.prank(fundMeContract.getOwner());
        fundMeContract.withdraw();

        // Assert
        vm.assertEq(
            fundMeContract.getOwner().balance,
            initialOwnerBalance + initialFundMeBalance
        );
        vm.assertEq(address(fundMeContract).balance, 0);
    }

    function testWithDrawWithMultipleFunders() external {
        for (uint160 i = 1; i < 10; i++) {
            hoax(address(i), INITIAL_BALANCE);
            fundMeContract.fund{value: 0.1 ether}();
        }

        uint256 startingOwnerBalance = fundMeContract.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMeContract).balance;

        // Act
        vm.prank(fundMeContract.getOwner());
        fundMeContract.withdraw();

        // Assert
        vm.assertEq(fundMeContract.getFundersCount(), 0);
        vm.assertEq(
            fundMeContract.getOwner().balance,
            startingOwnerBalance + startingFundMeBalance
        );
        vm.assertEq(address(fundMeContract).balance, 0);
    }

    function testCheaperWithDrawWithMultipleFunders() external {
        for (uint160 i = 1; i < 10; i++) {
            hoax(address(i), INITIAL_BALANCE);
            fundMeContract.fund{value: 0.1 ether}();
        }

        uint256 startingOwnerBalance = fundMeContract.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMeContract).balance;

        // Act
        vm.prank(fundMeContract.getOwner());
        fundMeContract.cheaperWithdraw();

        // Assert
        vm.assertEq(fundMeContract.getFundersCount(), 0);
        vm.assertEq(
            fundMeContract.getOwner().balance,
            startingOwnerBalance + startingFundMeBalance
        );
        vm.assertEq(address(fundMeContract).balance, 0);
    }
}
