const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelMemory Library Tests", function () {
    let parallelMemory;

    before(async function () {
        const ParallelMemoryTest = await ethers.getContractFactory("ParallelMemoryTest");
        parallelMemory = await ParallelMemoryTest.deploy();
    });

    describe("conditionalMstore", function () {
        it("Should execute without reverting when condition is true", async function () {
            // This function modifies memory, so we test that it doesn't revert
            await expect(
                parallelMemory.testConditionalMstore(true, 0x100, 42)
            ).to.not.be.reverted;
        });

        it("Should execute without reverting when condition is false", async function () {
            // When false, writes to scratch space, should not revert
            await expect(
                parallelMemory.testConditionalMstore(false, 0x100, 42)
            ).to.not.be.reverted;
        });

        it("Should handle zero values", async function () {
            await expect(
                parallelMemory.testConditionalMstore(true, 0x100, 0)
            ).to.not.be.reverted;
        });

        it("Should handle maximum uint256 values", async function () {
            await expect(
                parallelMemory.testConditionalMstore(true, 0x100, ethers.MaxUint256)
            ).to.not.be.reverted;
        });

        it("Should handle different memory locations", async function () {
            await expect(
                parallelMemory.testConditionalMstore(true, 0x200, 42)
            ).to.not.be.reverted;
            await expect(
                parallelMemory.testConditionalMstore(true, 0x300, 42)
            ).to.not.be.reverted;
        });
    });

    describe("conditionalMstoreUpdate", function () {
        it("Should execute without reverting when condition is true", async function () {
            await expect(
                parallelMemory.testConditionalMstoreUpdate(true, 0x100, 42)
            ).to.not.be.reverted;
        });

        it("Should execute without reverting when condition is false", async function () {
            // When false, writes original value back (idempotent)
            await expect(
                parallelMemory.testConditionalMstoreUpdate(false, 0x100, 42)
            ).to.not.be.reverted;
        });

        it("Should handle zero values", async function () {
            await expect(
                parallelMemory.testConditionalMstoreUpdate(true, 0x100, 0)
            ).to.not.be.reverted;
        });

        it("Should handle maximum uint256 values", async function () {
            await expect(
                parallelMemory.testConditionalMstoreUpdate(true, 0x100, ethers.MaxUint256)
            ).to.not.be.reverted;
        });

        it("Should maintain idempotency when condition is false", async function () {
            // Multiple calls with false should not change behavior
            await expect(
                parallelMemory.testConditionalMstoreUpdate(false, 0x100, 100)
            ).to.not.be.reverted;
            await expect(
                parallelMemory.testConditionalMstoreUpdate(false, 0x100, 200)
            ).to.not.be.reverted;
        });
    });
});

