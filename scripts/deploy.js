const { ethers } = require("hardhat");

/**
 * Deployment script
 * - Deploys AuthorizationManager
 * - Deploys SecureVault with AuthorizationManager address
 * - Logs deployed addresses and network info
 */
async function main() {
  // Get deployer account
  const [deployer] = await ethers.getSigners();

  console.log("Deployer address:", deployer.address);

  const network = await ethers.provider.getNetwork();
  console.log("Network chainId:", network.chainId.toString());

  // --------------------------------------------------
  // Deploy AuthorizationManager
  // --------------------------------------------------
  const AuthorizationManager = await ethers.getContractFactory(
    "AuthorizationManager"
  );
  const authorizationManager = await AuthorizationManager.deploy();
  await authorizationManager.waitForDeployment();

  const authAddress = await authorizationManager.getAddress();
  console.log("AuthorizationManager deployed at:", authAddress);

  // --------------------------------------------------
  // Deploy SecureVault
  // --------------------------------------------------
  const SecureVault = await ethers.getContractFactory("SecureVault");
  const secureVault = await SecureVault.deploy(authAddress);
  await secureVault.waitForDeployment();

  const vaultAddress = await secureVault.getAddress();
  console.log("SecureVault deployed at:", vaultAddress);

  console.log("Deployment completed successfully");
}

// Execute deployment
main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("Deployment failed:", error);
    process.exit(1);
  });
