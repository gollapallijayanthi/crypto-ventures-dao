import { ethers } from "hardhat";

async function main() {
  const accounts = await ethers.getSigners();

  const deployer = accounts[0];
  const member1 = accounts[1];
  const member2 = accounts[2];
  const member3 = accounts[3];

  console.log("Seeding DAO state...");

  // deployed addresses from deploy output
  const stakeManager = await ethers.getContractAt(
    "StakeManager",
    "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512"
  );

  const governance = await ethers.getContractAt(
    "Governance",
    "0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0"
  );

  /* ------------------ staking ------------------ */

  await stakeManager.connect(member1).stake({
    value: ethers.parseEther("10")
  });

  await stakeManager.connect(member2).stake({
    value: ethers.parseEther("5")
  });

  await stakeManager.connect(member3).stake({
    value: ethers.parseEther("1")
  });

  console.log("Members staked ETH");

  /* ------------------ proposal ------------------ */

  const tx = await governance.createProposal(
    member3.address,
    ethers.parseEther("1"),
    2, // Operational
    "Pay hosting and infrastructure costs"
  );

  await tx.wait();

  console.log("Sample proposal created");

  console.log(" DAO STATE SEEDED SUCCESSFULLY");
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
