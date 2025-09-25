import { ethers, getSigners } from "hardhat";

async function main() {
  const [deployer] = await getSigners(); // ✅ fixed

  console.log("Deploying contracts with account:", deployer.address);

  const TaskMarket = await ethers.getContractFactory("TaskMarket");
  const taskMarket = await TaskMarket.deploy();

  await taskMarket.deployed();
  console.log("TaskMarket deployed to:", taskMarket.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("Deployment failed:", error);
    process.exit(1);
  });
