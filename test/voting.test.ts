import { expect } from "chai";
import { ethers } from "hardhat";

describe("Voting", () => {
  it("Allows member to stake and vote", async () => {
    const [owner, voter] = await ethers.getSigners();

    const Roles = await ethers.getContractFactory("Roles");
    const roles = await Roles.deploy(owner.address);

    const Stake = await ethers.getContractFactory("StakeManager");
    const stake = await Stake.deploy();

    const Gov = await ethers.getContractFactory("Governance");
    const gov = await Gov.deploy(
      await stake.getAddress(),
      await roles.getAddress()
    );

    await stake.connect(voter).stake({
      value: ethers.parseEther("5")
    });

    await roles.grantRole(
      await roles.PROPOSER_ROLE(),
      owner.address
    );

    const tx = await gov.createProposal(
      voter.address,
      ethers.parseEther("1"),
      2,
      "Test vote"
    );

    await tx.wait();

    await ethers.provider.send("evm_increaseTime", [70]);
    await ethers.provider.send("evm_mine", []);

    await gov.connect(voter).vote(1, 1);

    const proposal = await gov.proposals(1);
    expect(proposal.forVotes).to.be.gt(0);
  });
});
