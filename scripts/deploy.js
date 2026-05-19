const { ethers } = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
  console.log("Deploying ERC20Token contract...");

  const ERC20Token = await ethers.getContractFactory("ERC20Token");

  const tokenName = "My Token";
  const tokenSymbol = "MTK";
  const decimals = 18;
  const totalSupply = ethers.parseUnits("1000000", decimals);

  console.log(`Token Name: ${tokenName}`);
  console.log(`Token Symbol: ${tokenSymbol}`);
  console.log(`Decimals: ${decimals}`);
  console.log(`Total Supply: ${totalSupply.toString()}`);

  const erc20Token = await ERC20Token.deploy(
    tokenName,
    tokenSymbol,
    decimals,
    totalSupply
  );

  await erc20Token.waitForDeployment();

  const deployedAddress = await erc20Token.getAddress();
  console.log(`✓ ERC20Token deployed to: ${deployedAddress}`);

  const name = await erc20Token.name();
  const symbol = await erc20Token.symbol();
  const supply = await erc20Token.totalSupply();
  console.log(`\n✓ Deployment Verified:`);
  console.log(`  Name: ${name}`);
  console.log(`  Symbol: ${symbol}`);
  console.log(`  Total Supply: ${supply.toString()}`);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
