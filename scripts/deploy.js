import { network } from "hardhat";

const { ethers } = await network.create();

const EventFactory = await ethers.getContractFactory("EventFactory");
console.log("Deploying EventFactory...");

  const factory = await EventFactory.deploy();

  await factory.waitForDeployment();

console.log("EventFactory deployed to:", await factory.getAddress());