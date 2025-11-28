// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MerkleAirdrop, IERC20} from "../../src/MerkleAirdrop.sol";
import {BagelToken} from "../../src/BagelToken.sol";
import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";
import {DeployMerkleAirdrop} from "../../script/DeployMerkleAirdrop.s.sol";
import {ZkSyncChainChecker} from "foundry-devops/src/ZkSyncChainChecker.sol";
import {CodeConstants} from "../../script/HelperConfig.s.sol";

contract MerkleAirdropTest is CodeConstants, ZkSyncChainChecker, Test {
    MerkleAirdrop airdrop;
    BagelToken token;
    address gasPayer;
    address user;
    uint256 userPrivKey;

    bytes32[] proof = [
        CodeConstants.MERKLE_PROOF_ONE,
        CodeConstants.MERKLE_PROOF_TWO
    ];

    function setUp() public {
        // if (!isZkSyncChain()) {
        //     DeployMerkleAirdrop deployer = new DeployMerkleAirdrop();
        //     (airdrop, token) = deployer.deployMerkleAirdrop();
        // } else {
        //     uint256 amountToSend = CodeConstants.CLAIM_AMOUNT * CodeConstants.NUMBER_OF_CLAIM_USERS;
        //     token = new BagelToken();
        //     airdrop = new MerkleAirdrop(CodeConstants.MERKLE_ROOT, token);
        //     token.mint(
        //         token.owner(),amountToSend
        //     );
        //     token.transfer(
        //         address(airdrop),amountToSend
        //     );
        // }

        DeployMerkleAirdrop deployer = new DeployMerkleAirdrop();
        (airdrop, token) = deployer.deployMerkleAirdrop();

        gasPayer = makeAddr("gasPayer");
        (user, userPrivKey) = makeAddrAndKey("user");
    }

    function signMessage(
        uint256 privKey,
        address account
    ) public view returns (uint8 v, bytes32 r, bytes32 s) {
        bytes32 hashedMessage = airdrop.getMessageHash(
            account,
            CodeConstants.CLAIM_AMOUNT
        );
        (v, r, s) = vm.sign(privKey, hashedMessage);
    }

    function testUsersCanClaim() public {
        uint256 startingBalance = token.balanceOf(user);

        // get the signature
        vm.startPrank(user);
        (uint8 v, bytes32 r, bytes32 s) = signMessage(userPrivKey, user);
        vm.stopPrank();

        // gasPayer claims the airdrop for the user
        vm.prank(gasPayer);
        airdrop.claim(user, CodeConstants.CLAIM_AMOUNT, proof, v, r, s);
        uint256 endingBalance = token.balanceOf(user);
        console2.log("Starting balance: %d", startingBalance);
        console2.log("Ending balance: %d", endingBalance);
        assertEq(endingBalance - startingBalance, CodeConstants.CLAIM_AMOUNT);
    }
}
