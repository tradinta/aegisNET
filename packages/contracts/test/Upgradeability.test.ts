import { expect } from "chai";
import { ethers, upgrades } from "hardhat";
import { RWAToken, RWATokenV2 } from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";

describe("RWAToken Upgradeability", function () {
    let token: any;
    let admin: SignerWithAddress;
    let compliance: SignerWithAddress;

    beforeEach(async function () {
        [admin, compliance] = await ethers.getSigners();
    });

    it("Should deploy V1 and be upgradeable", async function () {
        const RWATokenFactory = await ethers.getContractFactory("RWAToken");

        // Deploy Proxy
        token = await upgrades.deployProxy(RWATokenFactory, ["Gold Asset", "GOLD", admin.address, compliance.address], { kind: 'uups' });
        await token.waitForDeployment();

        expect(await token.name()).to.equal("Gold Asset");
        expect(await token.hasRole(await token.UPGRADER_ROLE(), admin.address)).to.be.true;
    });

    it("Should upgrade to V2 and preserve state", async function () {
        const RWATokenFactory = await ethers.getContractFactory("RWAToken");
        token = await upgrades.deployProxy(RWATokenFactory, ["Gold Asset", "GOLD", admin.address, compliance.address], { kind: 'uups' });
        await token.waitForDeployment();

        // Mint some tokens in V1
        // Need to grant CONTROLLER_ROLE to admin for testing mint
        const CONTROLLER_ROLE = await token.CONTROLLER_ROLE();
        await token.grantRole(CONTROLLER_ROLE, admin.address);
        await token.mint(admin.address, 1000);

        // Deploy V2 (Mocking a V2 by just redeploying same contract logic but pretending it's new for this test, 
        // or we'd create a specific RWATokenV2 artifact. For now, we reuse factory to test mechanism)
        const RWATokenFactoryV2 = await ethers.getContractFactory("RWAToken");

        // Upgrade
        const tokenV2 = await upgrades.upgradeProxy(await token.getAddress(), RWATokenFactoryV2);

        // Check state preserved
        expect(await tokenV2.balanceOf(admin.address)).to.equal(1000);
        expect(await tokenV2.getAddress()).to.equal(await token.getAddress());
    });
});
