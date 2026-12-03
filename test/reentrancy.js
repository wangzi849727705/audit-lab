const { ethers } = require("hardhat");
const assert = require("assert");

describe("Reentrancy PoC（重入漏洞复现 + 修复验证）", function () {
  it("漏洞版 Vault 被重入抽干", async function () {
    const [, victim] = await ethers.getSigners();

    const Vault = await ethers.getContractFactory("Vault");
    const vault = await Vault.deploy();
    await vault.waitForDeployment();

    // 受害者存入 10 ETH
    await vault.connect(victim).deposit({ value: ethers.parseEther("10") });

    const Attacker = await ethers.getContractFactory("Attacker");
    const attacker = await Attacker.deploy(await vault.getAddress());
    await attacker.waitForDeployment();

    // 攻击者用 1 ETH 启动，重入抽干
    await attacker.attack({ value: ethers.parseEther("1") });

    const vaultBal = await ethers.provider.getBalance(await vault.getAddress());
    const attackerBal = await ethers.provider.getBalance(await attacker.getAddress());

    console.log("[漏洞版] vault 余额   :", ethers.formatEther(vaultBal), "ETH");
    console.log("[漏洞版] attacker 余额 :", ethers.formatEther(attackerBal), "ETH");

    assert.strictEqual(vaultBal.toString(), "0", "Vault 应被抽干");
    console.log("✓ 复现成功：10 ETH 被盗，金库归零\n");
  });

  it("修复版 VaultFixed 挡住重入", async function () {
    const [, victim] = await ethers.getSigners();

    const VaultFixed = await ethers.getContractFactory("VaultFixed");
    const vault = await VaultFixed.deploy();
    await vault.waitForDeployment();

    await vault.connect(victim).deposit({ value: ethers.parseEther("10") });

    const Attacker = await ethers.getContractFactory("Attacker");
    const attacker = await Attacker.deploy(await vault.getAddress());
    await attacker.waitForDeployment();

    await attacker.attack({ value: ethers.parseEther("1") });

    const vaultBal = await ethers.provider.getBalance(await vault.getAddress());
    const attackerBal = await ethers.provider.getBalance(await attacker.getAddress());

    console.log("[修复版] vault 余额   :", ethers.formatEther(vaultBal), "ETH (应 = 10)");
    console.log("[修复版] attacker 余额 :", ethers.formatEther(attackerBal), "ETH (只拿回自己的 1 ETH)");

    assert.strictEqual(
      vaultBal.toString(),
      ethers.parseEther("10").toString(),
      "Vault 应保留受害者的 10 ETH"
    );
    console.log("✓ 修复验证成功：CEI + ReentrancyGuard 挡住了重入\n");
  });
});
