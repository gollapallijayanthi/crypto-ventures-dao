import { expect } from "chai";
import { ethers } from "hardhat";

describe("Timelock", () => {
  it("Queues and executes proposal after delay", async () => {
    const [owner] = await ethers.getSigners();

    const Roles = await ethers.getContractFactory("Roles");
    const roles = await Roles.deploy(owner.address);

    const Timelock = await ethers.getContractFactory("Timelock");
    const timelock = await Timelock.deploy(
      await roles.getAddress()
    );

    await roles.grantRole(
      await roles.EXECUTOR_ROLE(),
      owner.address
    );

    await timelock.queue(1, 2);

    await ethers.provider.send("evm_increaseTime", [7 * 3600]);
    await ethers.provider.send("evm_mine", []);

    await timelock.markExecuted(1);

    expect(await timelock.executed(1)).to.equal(true);
  });
});
