import { ethers } from "hardhat";

async function main() {
  const [deployer] = await ethers.getSigners();

  console.log("Deploying contracts with:", deployer.address);

  /* ------------------ Roles ------------------ */
  const Roles = await ethers.getContractFactory("Roles");
  const roles = await Roles.deploy(deployer.address);
  await roles.waitForDeployment();

  console.log("Roles deployed:", await roles.getAddress());

  /* ---------------- Stake Manager ---------------- */
  const StakeManager = await ethers.getContractFactory("StakeManager");
  const stakeManager = await StakeManager.deploy();
  await stakeManager.waitForDeployment();

  console.log("StakeManager deployed:", await stakeManager.getAddress());

  /* ---------------- Governance ---------------- */
  const Governance = await ethers.getContractFactory("Governance");
  const governance = await Governance.deploy(
    await stakeManager.getAddress(),
    await roles.getAddress()
  );
  await governance.waitForDeployment();

  console.log("Governance deployed:", await governance.getAddress());

  /* ---------------- Timelock ---------------- */
  const Timelock = await ethers.getContractFactory("Timelock");
  const timelock = await Timelock.deploy(
    await roles.getAddress()
  );
  await timelock.waitForDeployment();

  console.log("Timelock deployed:", await timelock.getAddress());

  /* ---------------- Treasury ---------------- */
  const Treasury = await ethers.getContractFactory("Treasury");
  const treasury = await Treasury.deploy(
    await roles.getAddress(),
    await timelock.getAddress()
  );
  await treasury.waitForDeployment();

  console.log("Treasury deployed:", await treasury.getAddress());

  console.log("\n DAO DEPLOYMENT COMPLETE");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
