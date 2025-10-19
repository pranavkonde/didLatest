// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {DecentralizedIdentityRegistry} from "../src/DecentralizedIdentityRegistry.sol";

contract DeployDecentralizedIdentityRegistry is Script {
    function run() external {
        string memory privateKeyString = vm.envString("PRIVATE_KEY");
        uint256 deployerPrivateKey = vm.parseUint(string.concat("0x", privateKeyString));
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deploying contracts with the account:", deployer);
        console.log("Account balance:", deployer.balance);
        
        vm.startBroadcast(deployerPrivateKey);
        
        DecentralizedIdentityRegistry registry = new DecentralizedIdentityRegistry();
        
        console.log("DecentralizedIdentityRegistry deployed to:", address(registry));
        
        vm.stopBroadcast();
        
        // Verify deployment
        console.log("Verifying deployment...");
        console.log("Contract address:", address(registry));
        console.log("Deployer address:", deployer);
    }
}
