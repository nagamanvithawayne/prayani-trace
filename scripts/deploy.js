const hre = require("hardhat");

async function main() {
  console.log("Deploying PrayaniTrace to", hre.network.name, "...");

  const PrayaniTrace = await hre.ethers.getContractFactory("PrayaniTrace");
  const contract = await PrayaniTrace.deploy();
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  console.log("\nDeployed! Contract address:", address);
  console.log("View it on Sepolia Etherscan:");
  console.log(`https://sepolia.etherscan.io/address/${address}`);
  console.log("\nSave this address — you'll need it in the front-end to connect.");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
