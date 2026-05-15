import { expect } from "chai";
import hre from "hardhat";


describe("Event System (Factory + NFT)", function () {
    let factory;
    let eventAddress;
    let eventNFT;
    let owner;
    let organizer;
    let user1;
    let user2;
    let ethers;

    beforeEach(async function () {
        const connection = await hre.network.create();
        ethers = connection.ethers; 
        [owner, organizer, user1, user2] = await ethers.getSigners();
        const Factory = await ethers.getContractFactory("EventFactory");
        factory = await Factory.deploy();
        await factory.waitForDeployment();
    });

    it("Should create an event via factory", async function () {
        const tx = await factory.connect(organizer).createEvent("Web3 Lagos", "W3L", 10, ethers.parseEther("0.01"));
        const receipt = await tx.wait();
        const events = await factory.getAllEvents();
        expect(events.length).to.equal(1);
        expect(events[0].name).to.equal("Web3 Lagos");
        expect(events[0].organizer).to.equal(organizer.address);
    });

    it("Should deploy NFT contract and allow minting", async function () {
        await factory.connect(organizer).createEvent("Test Event", "TST", 5, ethers.parseEther("0.01"));
        const events = await factory.getAllEvents();
        eventAddress = events[0].eventContract;
        eventNFT = await ethers.getContractAt("EventTicketNFT", eventAddress);
        await eventNFT.connect(user1).mintTicket("ipfs://ticket1", { value: ethers.parseEther("0.01") });
        expect(await eventNFT.balanceOf(user1.address)).to.equal(1);
        const ownerOfToken = await eventNFT.ownerOf(1);
        expect(ownerOfToken).to.equal(user1.address);
    });

    it("Should transfer NFT between users", async function () {
        await factory.connect(organizer).createEvent("Transfer Event", "TRF", 5, ethers.parseEther("0.01"));
        const events = await factory.getAllEvents();
        eventAddress = events[0].eventContract;
        eventNFT = await ethers.getContractAt("EventTicketNFT", eventAddress);
        await eventNFT.connect(user1).mintTicket("ipfs://ticket", { value: ethers.parseEther("0.01") });
        await eventNFT.connect(user1).transferFrom(user1.address, user2.address, 1);
        expect(await eventNFT.ownerOf(1)).to.equal(user2.address);
        expect(await eventNFT.balanceOf(user2.address)).to.equal(1);
    });

    it("Should approve and allow transfer by approved address", async function () {
        await factory.connect(organizer).createEvent("Approval Event", "APP", 5, ethers.parseEther("0.01"));
        const events = await factory.getAllEvents();
        eventAddress = events[0].eventContract;
        eventNFT = await ethers.getContractAt("EventTicketNFT", eventAddress);
        await eventNFT.connect(user1).mintTicket("ipfs://ticket", { value: ethers.parseEther("0.01") });
        await eventNFT.connect(user1).approve(user2.address, 1);
        const approved = await eventNFT.getApproved(1);
        expect(approved).to.equal(user2.address);
    });

    it("Should support safeTransferFrom", async function () {
        await factory.connect(organizer).createEvent("Safe Event", "SAFE", 5, ethers.parseEther("0.01"));
        const events = await factory.getAllEvents();
        eventAddress = events[0].eventContract;
        eventNFT = await ethers.getContractAt("EventTicketNFT", eventAddress);
        await eventNFT.connect(user1).mintTicket("ipfs://ticket", { value: ethers.parseEther("0.01") });
        await eventNFT.connect(user1)["safeTransferFrom(address,address,uint256)"](user1.address, user2.address, 1);
        expect(await eventNFT.ownerOf(1)).to.equal(user2.address);
    });

    it("Should track organizer events", async function () {
        await factory.connect(organizer).createEvent("Event A", "A", 5, ethers.parseEther("0.01"));
        await factory.connect(organizer).createEvent("Event B", "B", 5, ethers.parseEther("0.01"));
        const events = await factory.getOrganizerEvents(organizer.address);
        expect(events.length).to.equal(2);
    });

});