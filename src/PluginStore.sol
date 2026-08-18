//Buyer , middleman, seller
// struct to save name and avatar
// mapping for seller key and seller address
//mapping for seller address and plugin
//function set profile for all users
//register plugin with key and address and address. And get plugin with key.abi
//learn delegater call and abi.encodeWithSignature

// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract PluginStore {
    struct UserProfile {
        string name;
        string avatar;
    }

    mapping(address => UserProfile) public userProfiles;
    // mapping(string => address) public sellerToPlugin;
    mapping(string => address) public pluginRegistry;

    function setProfile(string memory name, string memory avatar) public {
        userProfiles[msg.sender] = UserProfile(name, avatar);
    }

    function registerPlugin(string memory key, address pluginAddress) public {
        pluginRegistry[key] = pluginAddress;
    }

    function getPlugin(string memory key) public view returns (address) {
        return pluginRegistry[key];
    }

    function runPluginView(string memory key, bytes memory data) public view returns (bytes memory) {
        address pluginAddress = pluginRegistry[key];
        require(pluginAddress != address(0), "Plugin not found");

        (bool success, bytes memory result) = pluginAddress.staticcall(data);
        require(success, "Plugin call failed");
        return result;
    }
}
