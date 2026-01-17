import { expect } from "chai";
import { ethers } from "hardhat";

describe("Governance", function () {
  it("Should deploy correctly", async () => {
    const [owner] = await ethers.getSigners();

    const Roles = await ethers.getContractFactory("Roles");
    const roles = await Roles.deploy(owner.address);

    const Stake = await ethers.getContractFactory("StakeManager");
    const stake = await Stake.deploy();

    const Gov = await ethers.getContractFactory("Governance");
    const gov = await Gov.deploy(
      await stake.getAddress(),
      await roles.getAddress()
    );

    expect(await gov.proposalCount()).to.equal(0);
  });
});
