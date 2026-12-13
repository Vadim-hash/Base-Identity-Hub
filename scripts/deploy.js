const hre = require("hardhat");
async function main() {
  const IdentityFactory = await hre.ethers.getContractFactory("BaseIdentityHub");
  const hub = await IdentityFactory.deploy();
  await hub.deployed();
  console.log("-> Base Identity Hub live at:", hub.address);
}
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
