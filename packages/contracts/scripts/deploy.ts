import { ethers } from "hardhat";

async function main() {
    const [deployer] = await ethers.getSigners();

    console.log("Deploying contracts with the account:", deployer.address);

    // 1. Deploy AssetFactory
    const AssetFactory = await ethers.getContractFactory("AssetFactory");
    const factory = await AssetFactory.deploy();
    await factory.waitForDeployment();
    const factoryAddress = await factory.getAddress();

    console.log("AssetFactory deployed to:", factoryAddress);

    // 2. Deploy SafeVault (YieldVault)
    // For demo purposes, we'll deploy a mock stablecoin first to accept as staking token
    const MockStable = await ethers.getContractFactory("RWAToken");
    const stable = await MockStable.deploy("Mock USDC", "mUSDC", deployer.address, deployer.address);
    await stable.waitForDeployment();
    const stableAddress = await stable.getAddress();

    console.log("Mock Stablecoin deployed to:", stableAddress);

    const YieldVault = await ethers.getContractFactory("YieldVault");
    const vault = await YieldVault.deploy(stableAddress);
    await vault.waitForDeployment();
    const vaultAddress = await vault.getAddress();

    console.log("YieldVault deployed to:", vaultAddress);

    // 3. Demo Interaction: Deploy a Gold Asset via Factory
    console.log("Deploying 'Gold Reserve' via Factory...");
    const tx = await factory.deployAsset("Gold Reserve", "GOLD", deployer.address);
    const receipt = await tx.wait();

    // In a real script we'd parse logs to get the address, 
    // but for now we'll just log that it happened.
    console.log("Gold Reserve Asset deployed!");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
