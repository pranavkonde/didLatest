// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/**
 * @title DecentralizedIdentityRegistry
 * @dev A smart contract for managing decentralized identities on Rootstock
 * @notice This contract allows users to create and manage their decentralized profiles
 *         linked to their wallet addresses, storing basic public information on-chain
 */
contract DecentralizedIdentityRegistry {
    
    // Struct to store user profile information
    struct Profile {
        string name;        // User's display name
        string bio;         // User's biography/description
        string avatar;      // Avatar URL or IPFS hash
        uint256 createdAt;  // Timestamp when profile was created
        uint256 updatedAt;  // Timestamp when profile was last updated
        bool exists;        // Flag to check if profile exists
    }
    
    // Mapping from wallet address to profile
    mapping(address => Profile) public profiles;
    
    // Array to store all registered addresses
    address[] public registeredAddresses;
    
    // Mapping to check if an address is registered
    mapping(address => bool) public isRegistered;
    
    // Events for tracking profile operations
    event ProfileCreated(address indexed user, string name, uint256 timestamp);
    event ProfileUpdated(address indexed user, string name, uint256 timestamp);
    event ProfileDeleted(address indexed user, uint256 timestamp);
    
    // Modifier to ensure only profile owner can modify their profile
    modifier onlyProfileOwner(address user) {
        require(msg.sender == user, "Only profile owner can perform this action");
        _;
    }
    
    // Modifier to ensure profile exists
    modifier profileExists(address user) {
        require(profiles[user].exists, "Profile does not exist");
        _;
    }
    
    /**
     * @dev Create a new decentralized identity profile
     * @param name User's display name
     * @param bio User's biography/description
     * @param avatar Avatar URL or IPFS hash
     */
    function createProfile(
        string memory name,
        string memory bio,
        string memory avatar
    ) external {
        require(!profiles[msg.sender].exists, "Profile already exists");
        require(bytes(name).length > 0, "Name cannot be empty");
        require(bytes(name).length <= 100, "Name too long");
        require(bytes(bio).length <= 500, "Bio too long");
        require(bytes(avatar).length <= 200, "Avatar URL too long");
        
        uint256 timestamp = block.timestamp;
        
        profiles[msg.sender] = Profile({
            name: name,
            bio: bio,
            avatar: avatar,
            createdAt: timestamp,
            updatedAt: timestamp,
            exists: true
        });
        
        // Add to registered addresses if not already registered
        if (!isRegistered[msg.sender]) {
            registeredAddresses.push(msg.sender);
            isRegistered[msg.sender] = true;
        }
        
        emit ProfileCreated(msg.sender, name, timestamp);
    }
    
    /**
     * @dev Update an existing profile
     * @param name New display name
     * @param bio New biography/description
     * @param avatar New avatar URL or IPFS hash
     */
    function updateProfile(
        string memory name,
        string memory bio,
        string memory avatar
    ) external profileExists(msg.sender) {
        require(bytes(name).length > 0, "Name cannot be empty");
        require(bytes(name).length <= 100, "Name too long");
        require(bytes(bio).length <= 500, "Bio too long");
        require(bytes(avatar).length <= 200, "Avatar URL too long");
        
        uint256 timestamp = block.timestamp;
        
        profiles[msg.sender].name = name;
        profiles[msg.sender].bio = bio;
        profiles[msg.sender].avatar = avatar;
        profiles[msg.sender].updatedAt = timestamp;
        
        emit ProfileUpdated(msg.sender, name, timestamp);
    }
    
    /**
     * @dev Update only the name of the profile
     * @param name New display name
     */
    function updateName(string memory name) external profileExists(msg.sender) {
        require(bytes(name).length > 0, "Name cannot be empty");
        require(bytes(name).length <= 100, "Name too long");
        
        profiles[msg.sender].name = name;
        profiles[msg.sender].updatedAt = block.timestamp;
        
        emit ProfileUpdated(msg.sender, name, block.timestamp);
    }
    
    /**
     * @dev Update only the bio of the profile
     * @param bio New biography/description
     */
    function updateBio(string memory bio) external profileExists(msg.sender) {
        require(bytes(bio).length <= 500, "Bio too long");
        
        profiles[msg.sender].bio = bio;
        profiles[msg.sender].updatedAt = block.timestamp;
        
        emit ProfileUpdated(msg.sender, profiles[msg.sender].name, block.timestamp);
    }
    
    /**
     * @dev Update only the avatar of the profile
     * @param avatar New avatar URL or IPFS hash
     */
    function updateAvatar(string memory avatar) external profileExists(msg.sender) {
        require(bytes(avatar).length <= 200, "Avatar URL too long");
        
        profiles[msg.sender].avatar = avatar;
        profiles[msg.sender].updatedAt = block.timestamp;
        
        emit ProfileUpdated(msg.sender, profiles[msg.sender].name, block.timestamp);
    }
    
    /**
     * @dev Delete a profile (sets exists to false)
     */
    function deleteProfile() external profileExists(msg.sender) {
        profiles[msg.sender].exists = false;
        
        emit ProfileDeleted(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Get profile information for a given address
     * @param user The address to get profile for
     * @return Profile struct containing all profile data
     */
    function getProfile(address user) external view returns (Profile memory) {
        require(profiles[user].exists, "Profile does not exist");
        return profiles[user];
    }
    
    /**
     * @dev Check if a profile exists for a given address
     * @param user The address to check
     * @return bool True if profile exists, false otherwise
     */
    function hasProfile(address user) external view returns (bool) {
        return profiles[user].exists;
    }
    
    /**
     * @dev Get the total number of registered profiles
     * @return uint256 Total number of registered profiles
     */
    function getTotalProfiles() external view returns (uint256) {
        return registeredAddresses.length;
    }
    
    /**
     * @dev Get all registered addresses
     * @return address[] Array of all registered addresses
     */
    function getAllRegisteredAddresses() external view returns (address[] memory) {
        return registeredAddresses;
    }
    
    /**
     * @dev Get registered addresses with pagination
     * @param offset Starting index
     * @param limit Maximum number of addresses to return
     * @return address[] Array of registered addresses
     */
    function getRegisteredAddresses(uint256 offset, uint256 limit) 
        external 
        view 
        returns (address[] memory) 
    {
        require(offset < registeredAddresses.length, "Offset out of bounds");
        
        uint256 end = offset + limit;
        if (end > registeredAddresses.length) {
            end = registeredAddresses.length;
        }
        
        address[] memory result = new address[](end - offset);
        for (uint256 i = offset; i < end; i++) {
            result[i - offset] = registeredAddresses[i];
        }
        
        return result;
    }
    
    /**
     * @dev Search for profiles by name (case-insensitive)
     * @param searchTerm The term to search for
     * @return address[] Array of addresses matching the search term
     */
    function searchProfilesByName(string memory searchTerm) 
        external 
        view 
        returns (address[] memory) 
    {
        require(bytes(searchTerm).length > 0, "Search term cannot be empty");
        
        // Count matches first
        uint256 matchCount = 0;
        for (uint256 i = 0; i < registeredAddresses.length; i++) {
            address user = registeredAddresses[i];
            if (profiles[user].exists && 
                _stringContains(profiles[user].name, searchTerm)) {
                matchCount++;
            }
        }
        
        // Create result array
        address[] memory matches = new address[](matchCount);
        uint256 index = 0;
        
        for (uint256 i = 0; i < registeredAddresses.length; i++) {
            address user = registeredAddresses[i];
            if (profiles[user].exists && 
                _stringContains(profiles[user].name, searchTerm)) {
                matches[index] = user;
                index++;
            }
        }
        
        return matches;
    }
    
    /**
     * @dev Internal function to check if a string contains a substring (case-insensitive)
     * @param str The string to search in
     * @param searchStr The substring to search for
     * @return bool True if substring is found, false otherwise
     */
    function _stringContains(string memory str, string memory searchStr) 
        internal 
        pure 
        returns (bool) 
    {
        bytes memory strBytes = bytes(str);
        bytes memory searchBytes = bytes(searchStr);
        
        if (searchBytes.length > strBytes.length) {
            return false;
        }
        
        for (uint256 i = 0; i <= strBytes.length - searchBytes.length; i++) {
            bool found = true;
            for (uint256 j = 0; j < searchBytes.length; j++) {
                if (_toLowerCase(strBytes[i + j]) != _toLowerCase(searchBytes[j])) {
                    found = false;
                    break;
                }
            }
            if (found) {
                return true;
            }
        }
        
        return false;
    }
    
    /**
     * @dev Internal function to convert character to lowercase
     * @param b The byte to convert
     * @return bytes1 The lowercase byte
     */
    function _toLowerCase(bytes1 b) internal pure returns (bytes1) {
        if (b >= 0x41 && b <= 0x5A) {
            return bytes1(uint8(b) + 32);
        }
        return b;
    }
}
