import { ethers, upgrades } from "hardhat";

async function main() {
    const [deployer] = await ethers.getSigners();
    console.log("Deploying contracts with the account:", deployer.address);

    // 1. Deploy AssetController
    const AssetController = await ethers.getContractFactory("AssetController");
    // Admin is deployer, Compliance Officer is deployer for demo
    const controller = await AssetController.deploy(deployer.address, deployer.address);
    await controller.waitForDeployment();
    const controllerAddress = await controller.getAddress();
    console.log("AssetController deployed to:", controllerAddress);

    // 2. Deploy RWAToken (UUPS Proxy)
    const RWAToken = await ethers.getContractFactory("RWAToken");
    // Initialize with: Name, Symbol, Admin, Controller
    const token = await upgrades.deployProxy(RWAToken, ["Aegis Gold", "AGLD", deployer.address, controllerAddress], { kind: 'uups' });
    await token.waitForDeployment();
    const tokenAddress = await token.getAddress();
    console.log("RWAToken (Proxy) deployed to:", tokenAddress);

    // 3. Setup Roles
    // The Token needs separate setup if manual; but deployProxy calls initialize().
    // Initialization granted CONTROLLER_ROLE to the passed controllerAddress.

    // 4. Verification Check
    const implAddress = await upgrades.erc1967.getImplementationAddress(tokenAddress);
    console.log("Implementation deployed to:", implAddress);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
