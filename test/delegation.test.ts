import { expect } from "chai";
import { ethers } from "hardhat";

describe("Delegation", () => {
  it("Allows delegation and revocation", async () => {
    const [a, b] = await ethers.getSigners();

    const Stake = await ethers.getContractFactory("StakeManager");
    const stake = await Stake.deploy();

    await stake.connect(a).delegate(b.address);
    expect(await stake.delegation(a.address)).to.equal(b.address);

    await stake.connect(a).revokeDelegation();
    expect(await stake.delegation(a.address)).to.equal(
      ethers.ZeroAddress
    );
  });
});
