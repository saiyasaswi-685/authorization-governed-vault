// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./AuthorizationManager.sol";

/**
 * @title SecureVault
 * @notice Holds funds and executes withdrawals only after authorization
 *         is validated by AuthorizationManager.
 */
contract SecureVault {
    /// @notice Reference to AuthorizationManager
    AuthorizationManager public authorizationManager;

    /// @notice Emitted when funds are deposited
    event Deposit(address indexed from, uint256 amount);

    /// @notice Emitted when funds are withdrawn
    event Withdrawal(address indexed to, uint256 amount);

    /**
     * @param _authorizationManager Address of deployed AuthorizationManager
     */
    constructor(address _authorizationManager) {
        require(_authorizationManager != address(0), "INVALID_AUTH_MANAGER");
        authorizationManager = AuthorizationManager(_authorizationManager);
    }

    /**
     * @notice Accept native currency deposits from any address
     */
    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /**
     * @notice Withdraw funds after authorization validation
     * @param recipient Address to receive funds
     * @param amount Amount of native currency to withdraw
     * @param nonce Unique authorization nonce
     * @param signature Off-chain generated authorization signature
     */
    function withdraw(
        address recipient,
        uint256 amount,
        uint256 nonce,
        bytes calldata signature
    ) external {
        require(recipient != address(0), "INVALID_RECIPIENT");
        require(amount > 0, "INVALID_AMOUNT");

        // Request authorization validation (single-use enforced there)
        bool authorized = authorizationManager.verifyAuthorization(
            address(this),
            recipient,
            amount,
            nonce,
            signature
        );

        require(authorized, "AUTHORIZATION_FAILED");

        // Ensure sufficient balance
        require(address(this).balance >= amount, "INSUFFICIENT_BALANCE");

        // Transfer funds AFTER all checks
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "TRANSFER_FAILED");

        emit Withdrawal(recipient, amount);
    }
}
