// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract AuthorizationManager {
    using ECDSA for bytes32;
    using MessageHashUtils for bytes32;

    mapping(bytes32 => bool) public usedAuthorizations;

    event AuthorizationConsumed(bytes32 indexed authorizationId);

    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        uint256 nonce,
        bytes calldata signature
    ) external returns (bool) {
        bytes32 authorizationId = keccak256(
            abi.encode(vault, block.chainid, recipient, amount, nonce)
        );

        require(!usedAuthorizations[authorizationId], "AUTH_ALREADY_USED");

        bytes32 ethSignedHash = authorizationId.toEthSignedMessageHash();
        address signer = ethSignedHash.recover(signature);

        require(signer != address(0), "INVALID_SIGNATURE");

        usedAuthorizations[authorizationId] = true;
        emit AuthorizationConsumed(authorizationId);

        return true;
    }
}
