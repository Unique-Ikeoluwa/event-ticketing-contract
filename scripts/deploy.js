import { network } from "hardhat";

const { ethers } = await network.create();

const adminMgt = await ethers.deployContract("AdminMgt");

await adminMgt.waitForDeployment();

console.log(
  "AdminMgt deployed to:",
  await adminMgt.getAddress()
);

const tokenAddress = "0x7bAadC5B4E31a68bDCcd1E8a8387966c39FB21db";
const nftAddress = "0x1A6BfCfA68260625bFB00edB59511DC49A262521";

const studentMgt = await ethers.deployContract(
  "StudentMgt",
  [tokenAddress, nftAddress]
);

await studentMgt.waitForDeployment();

console.log(
  "StudentMgt deployed to:",
  await studentMgt.getAddress()
);