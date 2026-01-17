import { expect } from "chai";
import { ethers } from "hardhat";

describe("Treasury", () => {
  it("Receives and transfers ETH", async () => {
    const [owner, user] = await ethers.getSigners();

    const Roles = await ethers.getContractFactory("Roles");
    const roles = await Roles.deploy(owner.address);

    const Timelock = await ethers.getContractFactory("Timelock");
    const timelock = await Timelock.deploy(
      await roles.getAddress()
    );

    const Treasury = await ethers.getContractFactory("Treasury");
    const treasury = await Treasury.deploy(
      await roles.getAddress(),
      await timelock.getAddress()
    );

    await owner.sendTransaction({
      to: await treasury.getAddress(),
      value: ethers.parseEther("5")
    });

    expect(
      await ethers.provider.getBalance(
        await treasury.getAddress()
      )
    ).to.equal(ethers.parseEther("5"));
  });
});
