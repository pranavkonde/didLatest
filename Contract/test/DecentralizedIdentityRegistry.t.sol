// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {DecentralizedIdentityRegistry} from "../src/DecentralizedIdentityRegistry.sol";

contract DecentralizedIdentityRegistryTest is Test {
    DecentralizedIdentityRegistry public registry;
    
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");
    address public charlie = makeAddr("charlie");
    
    function setUp() public {
        registry = new DecentralizedIdentityRegistry();
    }
    
    function testCreateProfile() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        // Check profile exists
        assertTrue(registry.hasProfile(alice));
        
        // Check profile data
        (string memory name, string memory bio, string memory avatar, uint256 createdAt, uint256 updatedAt, bool exists) = registry.profiles(alice);
        assertEq(name, "Alice Smith");
        assertEq(bio, "Blockchain enthusiast");
        assertEq(avatar, "https://example.com/alice.jpg");
        assertTrue(exists);
        assertEq(createdAt, updatedAt);
        
        // Check total profiles
        assertEq(registry.getTotalProfiles(), 1);
    }
    
    function testCreateProfileFailsIfAlreadyExists() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.prank(alice);
        vm.expectRevert("Profile already exists");
        registry.createProfile("Alice Johnson", "Developer", "https://example.com/alice2.jpg");
    }
    
    function testCreateProfileFailsWithEmptyName() public {
        vm.prank(alice);
        vm.expectRevert("Name cannot be empty");
        registry.createProfile("", "Blockchain enthusiast", "https://example.com/alice.jpg");
    }
    
    function testCreateProfileFailsWithLongName() public {
        string memory longName = "This is a very long name that exceeds the maximum allowed length of 100 characters and should cause the transaction to revert";
        
        vm.prank(alice);
        vm.expectRevert("Name too long");
        registry.createProfile(longName, "Blockchain enthusiast", "https://example.com/alice.jpg");
    }
    
    function testCreateProfileFailsWithLongBio() public {
        string memory longBio = "This is a very long bio that exceeds the maximum allowed length of 500 characters. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum. Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium.";
        
        vm.prank(alice);
        vm.expectRevert("Bio too long");
        registry.createProfile("Alice Smith", longBio, "https://example.com/alice.jpg");
    }
    
    function testCreateProfileFailsWithLongAvatar() public {
        string memory longAvatar = "https://example.com/very/long/path/to/avatar/image/that/exceeds/the/maximum/allowed/length/of/200/characters/and/should/cause/the/transaction/to/revert/because/it/is/too/long/for/the/avatar/field/this/is/even/longer/to/ensure/it/exceeds/200/characters/limit";
        
        vm.prank(alice);
        vm.expectRevert("Avatar URL too long");
        registry.createProfile("Alice Smith", "Blockchain enthusiast", longAvatar);
    }
    
    function testUpdateProfile() public {
        // Create initial profile
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        uint256 initialTimestamp = block.timestamp;
        
        // Update profile
        vm.warp(block.timestamp + 1);
        vm.prank(alice);
        registry.updateProfile("Alice Johnson", "DeFi developer", "https://example.com/alice2.jpg");
        
        // Check updated data
        (string memory name, string memory bio, string memory avatar, uint256 createdAt, uint256 updatedAt, bool exists) = registry.profiles(alice);
        assertEq(name, "Alice Johnson");
        assertEq(bio, "DeFi developer");
        assertEq(avatar, "https://example.com/alice2.jpg");
        assertTrue(exists);
        assertEq(createdAt, initialTimestamp);
        assertEq(updatedAt, initialTimestamp + 1);
    }
    
    function testUpdateProfileFailsIfNotExists() public {
        vm.prank(alice);
        vm.expectRevert("Profile does not exist");
        registry.updateProfile("Alice Johnson", "DeFi developer", "https://example.com/alice2.jpg");
    }
    
    function testUpdateName() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.warp(block.timestamp + 1);
        vm.prank(alice);
        registry.updateName("Alice Johnson");
        
        (string memory name, , , , uint256 updatedAt, ) = registry.profiles(alice);
        assertEq(name, "Alice Johnson");
        assertEq(updatedAt, block.timestamp);
    }
    
    function testUpdateBio() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.warp(block.timestamp + 1);
        vm.prank(alice);
        registry.updateBio("DeFi developer and researcher");
        
        (, string memory bio, , , uint256 updatedAt, ) = registry.profiles(alice);
        assertEq(bio, "DeFi developer and researcher");
        assertEq(updatedAt, block.timestamp);
    }
    
    function testUpdateAvatar() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.warp(block.timestamp + 1);
        vm.prank(alice);
        registry.updateAvatar("https://example.com/alice2.jpg");
        
        (, , string memory avatar, , uint256 updatedAt, ) = registry.profiles(alice);
        assertEq(avatar, "https://example.com/alice2.jpg");
        assertEq(updatedAt, block.timestamp);
    }
    
    function testDeleteProfile() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        assertTrue(registry.hasProfile(alice));
        
        vm.prank(alice);
        registry.deleteProfile();
        
        assertFalse(registry.hasProfile(alice));
        
        (, , , , , bool exists) = registry.profiles(alice);
        assertFalse(exists);
    }
    
    function testDeleteProfileFailsIfNotExists() public {
        vm.prank(alice);
        vm.expectRevert("Profile does not exist");
        registry.deleteProfile();
    }
    
    function testGetProfile() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        DecentralizedIdentityRegistry.Profile memory profile = registry.getProfile(alice);
        assertEq(profile.name, "Alice Smith");
        assertEq(profile.bio, "Blockchain enthusiast");
        assertEq(profile.avatar, "https://example.com/alice.jpg");
        assertTrue(profile.exists);
    }
    
    function testGetProfileFailsIfNotExists() public {
        vm.expectRevert("Profile does not exist");
        registry.getProfile(alice);
    }
    
    function testMultipleProfiles() public {
        // Create profiles for multiple users
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.prank(bob);
        registry.createProfile("Bob Johnson", "Smart contract developer", "https://example.com/bob.jpg");
        
        vm.prank(charlie);
        registry.createProfile("Charlie Brown", "DeFi researcher", "https://example.com/charlie.jpg");
        
        // Check total profiles
        assertEq(registry.getTotalProfiles(), 3);
        
        // Check all profiles exist
        assertTrue(registry.hasProfile(alice));
        assertTrue(registry.hasProfile(bob));
        assertTrue(registry.hasProfile(charlie));
        
        // Check individual profiles
        (string memory aliceName, , , , , ) = registry.profiles(alice);
        (string memory bobName, , , , , ) = registry.profiles(bob);
        (string memory charlieName, , , , , ) = registry.profiles(charlie);
        
        assertEq(aliceName, "Alice Smith");
        assertEq(bobName, "Bob Johnson");
        assertEq(charlieName, "Charlie Brown");
    }
    
    function testGetAllRegisteredAddresses() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.prank(bob);
        registry.createProfile("Bob Johnson", "Smart contract developer", "https://example.com/bob.jpg");
        
        address[] memory addresses = registry.getAllRegisteredAddresses();
        assertEq(addresses.length, 2);
        assertEq(addresses[0], alice);
        assertEq(addresses[1], bob);
    }
    
    function testGetRegisteredAddressesWithPagination() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.prank(bob);
        registry.createProfile("Bob Johnson", "Smart contract developer", "https://example.com/bob.jpg");
        
        vm.prank(charlie);
        registry.createProfile("Charlie Brown", "DeFi researcher", "https://example.com/charlie.jpg");
        
        // Test pagination
        address[] memory firstPage = registry.getRegisteredAddresses(0, 2);
        assertEq(firstPage.length, 2);
        assertEq(firstPage[0], alice);
        assertEq(firstPage[1], bob);
        
        address[] memory secondPage = registry.getRegisteredAddresses(2, 2);
        assertEq(secondPage.length, 1);
        assertEq(secondPage[0], charlie);
    }
    
    function testSearchProfilesByName() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.prank(bob);
        registry.createProfile("Bob Johnson", "Smart contract developer", "https://example.com/bob.jpg");
        
        vm.prank(charlie);
        registry.createProfile("Charlie Brown", "DeFi researcher", "https://example.com/charlie.jpg");
        
        // Search for "Alice"
        address[] memory aliceResults = registry.searchProfilesByName("Alice");
        assertEq(aliceResults.length, 1);
        assertEq(aliceResults[0], alice);
        
        // Search for "Bob"
        address[] memory bobResults = registry.searchProfilesByName("Bob");
        assertEq(bobResults.length, 1);
        assertEq(bobResults[0], bob);
        
        // Search for "Charlie"
        address[] memory charlieResults = registry.searchProfilesByName("Charlie");
        assertEq(charlieResults.length, 1);
        assertEq(charlieResults[0], charlie);
        
        // Search for non-existent name
        address[] memory noResults = registry.searchProfilesByName("David");
        assertEq(noResults.length, 0);
    }
    
    function testSearchProfilesByNameCaseInsensitive() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.prank(bob);
        registry.createProfile("Bob Johnson", "Smart contract developer", "https://example.com/bob.jpg");
        
        // Search with lowercase
        address[] memory aliceResults = registry.searchProfilesByName("alice");
        assertEq(aliceResults.length, 1);
        assertEq(aliceResults[0], alice);
        
        // Search with uppercase
        address[] memory bobResults = registry.searchProfilesByName("BOB");
        assertEq(bobResults.length, 1);
        assertEq(bobResults[0], bob);
    }
    
    function testSearchProfilesByNameFailsWithEmptyTerm() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        vm.expectRevert("Search term cannot be empty");
        registry.searchProfilesByName("");
    }
    
    function testEvents() public {
        // Test ProfileCreated event
        vm.prank(alice);
        vm.expectEmit(true, false, false, true);
        emit DecentralizedIdentityRegistry.ProfileCreated(alice, "Alice Smith", block.timestamp);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        // Test ProfileUpdated event
        vm.warp(block.timestamp + 1);
        vm.prank(alice);
        vm.expectEmit(true, false, false, true);
        emit DecentralizedIdentityRegistry.ProfileUpdated(alice, "Alice Johnson", block.timestamp);
        registry.updateProfile("Alice Johnson", "DeFi developer", "https://example.com/alice2.jpg");
        
        // Test ProfileDeleted event
        vm.warp(block.timestamp + 1);
        vm.prank(alice);
        vm.expectEmit(true, false, false, true);
        emit DecentralizedIdentityRegistry.ProfileDeleted(alice, block.timestamp);
        registry.deleteProfile();
    }
    
    function testOnlyProfileOwnerCanModify() public {
        vm.prank(alice);
        registry.createProfile("Alice Smith", "Blockchain enthusiast", "https://example.com/alice.jpg");
        
        // Bob tries to update Alice's profile
        vm.prank(bob);
        vm.expectRevert("Profile does not exist");
        registry.updateProfile("Alice Johnson", "DeFi developer", "https://example.com/alice2.jpg");
        
        // Bob tries to delete Alice's profile
        vm.prank(bob);
        vm.expectRevert("Profile does not exist");
        registry.deleteProfile();
    }
}
