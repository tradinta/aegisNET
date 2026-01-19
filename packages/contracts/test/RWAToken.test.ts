import { expect } from "chai";
import { ethers } from "hardhat";
import { RWAToken } from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";

describe("RWAToken", function () {
    let token: any;
    let admin: SignerWithAddress;
    let compliance: SignerWithAddress;
    let user: SignerWithAddress;

    beforeEach(async function () {
        [admin, compliance, user] = await ethers.getSigners();
        const RWATokenFactory = await ethers.getContractFactory("RWAToken");
        token = await RWATokenFactory.deploy("Gold Asset", "GOLD", admin.address, compliance.address);
    });

    it("Should set the right admin and compliance roles", async function () {
        const DEFAULT_ADMIN_ROLE = await token.DEFAULT_ADMIN_ROLE();
        const COMPLIANCE_ROLE = await token.COMPLIANCE_ROLE();

        expect(await token.hasRole(DEFAULT_ADMIN_ROLE, admin.address)).to.be.true;
        expect(await token.hasRole(COMPLIANCE_ROLE, compliance.address)).to.be.true;
    });

    it("Should fail transfer if not whitelisted", async function () {
        const amount = ethers.parseEther("100");
        await token.mint(admin.address, amount);

        // User is not whitelisted, transfer should fail
        await expect(token.transfer(user.address, amount)).to.be.revertedWith("RWAToken: Recipient not whitelisted");
    });

    it("Should allow transfer if both sender and recipient are whitelisted", async function () {
        // Whitelist admin (sender) and user (recipient)
        await token.connect(compliance).setWhitelist(admin.address, true);
        await token.connect(compliance).setWhitelist(user.address, true);

        const amount = ethers.parseEther("100");
        await token.mint(admin.address, amount);

        // Should succeed now
        await token.transfer(user.address, amount);

        expect(await token.balanceOf(user.address)).to.equal(amount);
    });

    it("Should fail transfer when paused", async function () {
        await token.connect(compliance).setWhitelist(admin.address, true);
        await token.connect(compliance).setWhitelist(user.address, true);

        const amount = ethers.parseEther("100");
        await token.mint(admin.address, amount);

        await token.connect(compliance).pause();

        await expect(token.transfer(user.address, amount)).to.be.revertedWithCustomError(token, "EnforcedPause");
    });
});
