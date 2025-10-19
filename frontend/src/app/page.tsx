'use client';

import { ConnectButton } from '@rainbow-me/rainbowkit';
import { useAccount, useReadContract, useWriteContract, useWaitForTransactionReceipt } from 'wagmi';
import { useState, useEffect } from 'react';
import { DECENTRALIZED_IDENTITY_REGISTRY_ABI, CONTRACT_ADDRESS, Profile } from '@/lib/contract';

export default function Home() {
  const { address, isConnected } = useAccount();
  const { writeContract } = useWriteContract();
  const [profile, setProfile] = useState<Profile | null>(null);
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState({
    name: '',
    bio: '',
    avatar: ''
  });
  const [searchTerm, setSearchTerm] = useState('');
  const [searchResults, setSearchResults] = useState<string[]>([]);

  // Read user's profile
  const { data: userProfile, refetch: refetchProfile } = useReadContract({
    address: CONTRACT_ADDRESS as `0x${string}`,
    abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
    functionName: 'getProfile',
    args: address ? [address] : undefined,
    query: {
      enabled: !!address,
    },
  });

  // Check if user has a profile
  const { data: hasProfile } = useReadContract({
    address: CONTRACT_ADDRESS as `0x${string}`,
    abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
    functionName: 'hasProfile',
    args: address ? [address] : undefined,
    query: {
      enabled: !!address,
    },
  });

  // Get total profiles count
  const { data: totalProfiles, error: totalProfilesError } = useReadContract({
    address: CONTRACT_ADDRESS as `0x${string}`,
    abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
    functionName: 'getTotalProfiles',
    query: {
      enabled: CONTRACT_ADDRESS !== '0x0000000000000000000000000000000000000000',
    },
  });

  // Debug logging
  useEffect(() => {
    console.log('Contract Address:', CONTRACT_ADDRESS);
    console.log('Total Profiles:', totalProfiles);
    console.log('Total Profiles Error:', totalProfilesError);
  }, [totalProfiles, totalProfilesError]);

  // Wait for transaction receipt
  const { isLoading: isTransactionPending } = useWaitForTransactionReceipt();

  useEffect(() => {
    if (userProfile) {
      setProfile(userProfile as Profile);
      setFormData({
        name: userProfile.name,
        bio: userProfile.bio,
        avatar: userProfile.avatar
      });
    }
  }, [userProfile]);

  const handleCreateProfile = async () => {
    if (!address) return;
    
    try {
      await writeContract({
        address: CONTRACT_ADDRESS as `0x${string}`,
        abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
        functionName: 'createProfile',
        args: [formData.name, formData.bio, formData.avatar],
      });
      
      // Refetch profile after transaction
      setTimeout(() => {
        refetchProfile();
      }, 2000);
    } catch (error) {
      console.error('Error creating profile:', error);
    }
  };

  const handleUpdateProfile = async () => {
    if (!address) return;
    
    try {
      await writeContract({
        address: CONTRACT_ADDRESS as `0x${string}`,
        abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
        functionName: 'updateProfile',
        args: [formData.name, formData.bio, formData.avatar],
      });
      
      setIsEditing(false);
      // Refetch profile after transaction
      setTimeout(() => {
        refetchProfile();
      }, 2000);
    } catch (error) {
      console.error('Error updating profile:', error);
    }
  };

  const handleDeleteProfile = async () => {
    if (!address) return;
    
    try {
      await writeContract({
        address: CONTRACT_ADDRESS as `0x${string}`,
        abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
        functionName: 'deleteProfile',
      });
      
      // Refetch profile after transaction
      setTimeout(() => {
        refetchProfile();
      }, 2000);
    } catch (error) {
      console.error('Error deleting profile:', error);
    }
  };

  // Search profiles using read contract
  const { data: searchResultsData, refetch: refetchSearch } = useReadContract({
    address: CONTRACT_ADDRESS as `0x${string}`,
    abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
    functionName: 'searchProfilesByName',
    args: searchTerm ? [searchTerm] : undefined,
    query: {
      enabled: false, // Only run when manually triggered
    },
  });

  const handleSearch = async () => {
    if (!searchTerm.trim()) return;
    refetchSearch();
  };

  useEffect(() => {
    if (searchResultsData) {
      setSearchResults(searchResultsData as string[]);
    }
  }, [searchResultsData]);

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 dark:from-gray-900 dark:to-gray-800">
      <div className="container mx-auto px-4 py-8">
        {/* Header */}
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-4xl font-bold text-gray-900 dark:text-white">
              Decentralized Identity Registry
            </h1>
            <p className="text-gray-600 dark:text-gray-300 mt-2">
              Create and manage your decentralized identity on Rootstock
            </p>
          </div>
          <ConnectButton />
        </div>

        {/* Stats */}
        <div className="bg-white dark:bg-gray-800 rounded-lg shadow-md p-6 mb-8">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <div className="text-center">
              <div className="text-2xl font-bold text-blue-600 dark:text-blue-400">
                {totalProfiles?.toString() || '0'}
              </div>
              <div className="text-gray-600 dark:text-gray-300">Total Profiles</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-green-600 dark:text-green-400">
                {isConnected ? 'Connected' : 'Disconnected'}
              </div>
              <div className="text-gray-600 dark:text-gray-300">Wallet Status</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold text-purple-600 dark:text-purple-400">
                Rootstock Testnet
              </div>
              <div className="text-gray-600 dark:text-gray-300">Network</div>
            </div>
          </div>
        </div>

        {!isConnected ? (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow-md p-8 text-center">
            <h2 className="text-2xl font-semibold text-gray-900 dark:text-white mb-4">
              Connect Your Wallet
            </h2>
            <p className="text-gray-600 dark:text-gray-300 mb-6">
              Connect your Rootstock wallet to create and manage your decentralized identity
            </p>
            <ConnectButton />
          </div>
        ) : (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
            {/* Profile Management */}
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow-md p-6">
              <h2 className="text-2xl font-semibold text-gray-900 dark:text-white mb-6">
                Your Profile
              </h2>
              
              {hasProfile ? (
                <div>
                  {profile && (
                    <div className="mb-6">
                      <div className="flex items-center space-x-4 mb-4">
                        {profile.avatar && (
                          <img
                            src={profile.avatar}
                            alt="Avatar"
                            className="w-16 h-16 rounded-full object-cover"
                            onError={(e) => {
                              e.currentTarget.src = '/default-avatar.png';
                            }}
                          />
                        )}
                        <div>
                          <h3 className="text-xl font-semibold text-gray-900 dark:text-white">
                            {profile.name}
                          </h3>
                          <p className="text-gray-600 dark:text-gray-300">
                            {profile.bio}
                          </p>
                          <p className="text-sm text-gray-500 dark:text-gray-400">
                            Created: {new Date(Number(profile.createdAt) * 1000).toLocaleDateString()}
                          </p>
                        </div>
                      </div>
                    </div>
                  )}
                  
                  <div className="flex space-x-2">
                    <button
                      onClick={() => setIsEditing(!isEditing)}
                      className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors"
                    >
                      {isEditing ? 'Cancel' : 'Edit Profile'}
                    </button>
                    <button
                      onClick={handleDeleteProfile}
                      className="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-colors"
                    >
                      Delete Profile
                    </button>
                  </div>
                </div>
              ) : (
                <div>
                  <p className="text-gray-600 dark:text-gray-300 mb-4">
                    You don't have a profile yet. Create one to get started!
                  </p>
                </div>
              )}

              {/* Profile Form */}
              {(isEditing || !hasProfile) && (
                <div className="mt-6 space-y-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Name *
                    </label>
                    <input
                      type="text"
                      value={formData.name}
                      onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                      className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent dark:bg-gray-700 dark:text-white"
                      placeholder="Enter your name"
                      maxLength={100}
                    />
                  </div>
                  
                  <div>
                    <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Bio
                    </label>
                    <textarea
                      value={formData.bio}
                      onChange={(e) => setFormData({ ...formData, bio: e.target.value })}
                      className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent dark:bg-gray-700 dark:text-white"
                      placeholder="Tell us about yourself"
                      rows={3}
                      maxLength={500}
                    />
                  </div>
                  
                  <div>
                    <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Avatar URL
                    </label>
                    <input
                      type="url"
                      value={formData.avatar}
                      onChange={(e) => setFormData({ ...formData, avatar: e.target.value })}
                      className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent dark:bg-gray-700 dark:text-white"
                      placeholder="https://example.com/avatar.jpg"
                      maxLength={200}
                    />
                  </div>
                  
                  <button
                    onClick={hasProfile ? handleUpdateProfile : handleCreateProfile}
                    disabled={!formData.name.trim() || isTransactionPending}
                    className="w-full px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    {isTransactionPending ? 'Processing...' : (hasProfile ? 'Update Profile' : 'Create Profile')}
                  </button>
                </div>
              )}
            </div>

            {/* Search Profiles */}
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow-md p-6">
              <h2 className="text-2xl font-semibold text-gray-900 dark:text-white mb-6">
                Search Profiles
              </h2>
              
              <div className="space-y-4">
                <div>
                  <input
                    type="text"
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                    className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent dark:bg-gray-700 dark:text-white"
                    placeholder="Search by name..."
                  />
                </div>
                
                <button
                  onClick={handleSearch}
                  disabled={!searchTerm.trim()}
                  className="w-full px-4 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  Search
                </button>
                
                {searchResults.length > 0 && (
                  <div className="mt-4">
                    <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-2">
                      Search Results
                    </h3>
                    <div className="space-y-2">
                      {searchResults.map((address, index) => (
                        <div key={index} className="p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
                          <p className="text-sm font-mono text-gray-600 dark:text-gray-300">
                            {address}
                          </p>
                        </div>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
