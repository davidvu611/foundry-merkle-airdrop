// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {Script} from "forge-std/Script.sol";

abstract contract CodeConstants {
    uint256 constant CLAIM_AMOUNT = 25 * 1e18;
    // Must equal the length of whitelist varriable in GenerateInput.s.sol
    uint256 constant NUMBER_OF_CLAIM_USERS = 4;

    // From target\output.json
    bytes32 public constant MERKLE_ROOT =
        0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;
    bytes32 public constant MERKLE_PROOF_ONE =
        0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a;
    bytes32 public constant MERKLE_PROOF_TWO =
        0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576;

    /*//////////////////////////////////////////////////////////////
                               CHAIN IDS
    //////////////////////////////////////////////////////////////*/
    uint256 public constant ETH_SEPOLIA_CHAIN_ID = 11155111;
    // uint256 public constant ZKSYNC_SEPOLIA_CHAIN_ID = 300;
    uint256 public constant LOCAL_CHAIN_ID = 31337;
    uint constant MAIN_ETH_CHAINID = 1;
}

contract HelperConfig is CodeConstants, Script {
    NetworkConfig public activeNetworkConfig;

    struct NetworkConfig {
        uint256 chainId;
    }

    constructor() {
        activeNetworkConfig = getConfigByChainId(block.chainid);
    }

    function getSepoliaEthConfig() public view returns (NetworkConfig memory) {
        return NetworkConfig({chainId: block.chainid});
    }

    function getMainEthConfig() public view returns (NetworkConfig memory) {
        return NetworkConfig({chainId: block.chainid});
    }

    function getOrCreateAnvilEthConfig()
        public
        view
        returns (NetworkConfig memory)
    {
        if (activeNetworkConfig.chainId != 0) {
            return activeNetworkConfig;
        }
        return NetworkConfig({chainId: block.chainid});
    }

    function getConfigByChainId(
        uint256 chainId
    ) public view returns (NetworkConfig memory) {
        if (chainId == ETH_SEPOLIA_CHAIN_ID) {
            return getSepoliaEthConfig();
        }
        if (chainId == MAIN_ETH_CHAINID) {
            return getMainEthConfig();
        } else {
            return getOrCreateAnvilEthConfig();
        }
    }
}
