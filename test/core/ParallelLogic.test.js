const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelLogic Library Tests", function () {
    let parallelLogic;

    before(async function () {
        const ParallelLogicTest = await ethers.getContractFactory("ParallelLogicTest");
        parallelLogic = await ParallelLogicTest.deploy();
    });

    describe("select", function () {
        it("Should return first value when condition is true", async function () {
            expect(await parallelLogic.testSelect(true, 100, 50)).to.equal(100);
            expect(await parallelLogic.testSelect(true, 0, 1)).to.equal(0);
            expect(await parallelLogic.testSelect(true, ethers.MaxUint256, 0)).to.equal(ethers.MaxUint256);
        });

        it("Should return second value when condition is false", async function () {
            expect(await parallelLogic.testSelect(false, 100, 50)).to.equal(50);
            expect(await parallelLogic.testSelect(false, 0, 1)).to.equal(1);
            expect(await parallelLogic.testSelect(false, ethers.MaxUint256, 0)).to.equal(0);
        });

        it("Should handle equal values correctly", async function () {
            expect(await parallelLogic.testSelect(true, 42, 42)).to.equal(42);
            expect(await parallelLogic.testSelect(false, 42, 42)).to.equal(42);
        });

        it("Should handle zero values correctly", async function () {
            expect(await parallelLogic.testSelect(true, 0, 100)).to.equal(0);
            expect(await parallelLogic.testSelect(false, 100, 0)).to.equal(0);
        });

        it("Should handle maximum uint256 values", async function () {
            const max = ethers.MaxUint256;
            expect(await parallelLogic.testSelect(true, max, 0)).to.equal(max);
            expect(await parallelLogic.testSelect(false, 0, max)).to.equal(max);
        });
    });

    describe("conditionalSwap", function () {
        it("Should swap values when condition is true", async function () {
            const result = await parallelLogic.testConditionalSwap(true, 10, 20);
            expect(result[0]).to.equal(20);
            expect(result[1]).to.equal(10);
        });

        it("Should not swap values when condition is false", async function () {
            const result = await parallelLogic.testConditionalSwap(false, 10, 20);
            expect(result[0]).to.equal(10);
            expect(result[1]).to.equal(20);
        });

        it("Should handle equal values", async function () {
            const result1 = await parallelLogic.testConditionalSwap(true, 42, 42);
            expect(result1[0]).to.equal(42);
            expect(result1[1]).to.equal(42);

            const result2 = await parallelLogic.testConditionalSwap(false, 42, 42);
            expect(result2[0]).to.equal(42);
            expect(result2[1]).to.equal(42);
        });

        it("Should handle zero values", async function () {
            const result1 = await parallelLogic.testConditionalSwap(true, 0, 100);
            expect(result1[0]).to.equal(100);
            expect(result1[1]).to.equal(0);

            const result2 = await parallelLogic.testConditionalSwap(false, 0, 100);
            expect(result2[0]).to.equal(0);
            expect(result2[1]).to.equal(100);
        });

        it("Should handle maximum uint256 values", async function () {
            const max = ethers.MaxUint256;
            const result = await parallelLogic.testConditionalSwap(true, max, 0);
            expect(result[0]).to.equal(0);
            expect(result[1]).to.equal(max);
        });
    });

    describe("min", function () {
        it("Should return smaller value when first is smaller", async function () {
            expect(await parallelLogic.testMin(10, 20)).to.equal(10);
            expect(await parallelLogic.testMin(0, 100)).to.equal(0);
            expect(await parallelLogic.testMin(1, ethers.MaxUint256)).to.equal(1);
        });

        it("Should return smaller value when second is smaller", async function () {
            expect(await parallelLogic.testMin(20, 10)).to.equal(10);
            expect(await parallelLogic.testMin(100, 0)).to.equal(0);
            expect(await parallelLogic.testMin(ethers.MaxUint256, 1)).to.equal(1);
        });

        it("Should return same value when both are equal", async function () {
            expect(await parallelLogic.testMin(42, 42)).to.equal(42);
            expect(await parallelLogic.testMin(0, 0)).to.equal(0);
            expect(await parallelLogic.testMin(ethers.MaxUint256, ethers.MaxUint256)).to.equal(ethers.MaxUint256);
        });

        it("Should handle zero correctly", async function () {
            expect(await parallelLogic.testMin(0, 1)).to.equal(0);
            expect(await parallelLogic.testMin(1, 0)).to.equal(0);
        });
    });

    describe("max", function () {
        it("Should return larger value when first is larger", async function () {
            expect(await parallelLogic.testMax(20, 10)).to.equal(20);
            expect(await parallelLogic.testMax(100, 0)).to.equal(100);
            expect(await parallelLogic.testMax(ethers.MaxUint256, 1)).to.equal(ethers.MaxUint256);
        });

        it("Should return larger value when second is larger", async function () {
            expect(await parallelLogic.testMax(10, 20)).to.equal(20);
            expect(await parallelLogic.testMax(0, 100)).to.equal(100);
            expect(await parallelLogic.testMax(1, ethers.MaxUint256)).to.equal(ethers.MaxUint256);
        });

        it("Should return same value when both are equal", async function () {
            expect(await parallelLogic.testMax(42, 42)).to.equal(42);
            expect(await parallelLogic.testMax(0, 0)).to.equal(0);
            expect(await parallelLogic.testMax(ethers.MaxUint256, ethers.MaxUint256)).to.equal(ethers.MaxUint256);
        });

        it("Should handle zero correctly", async function () {
            expect(await parallelLogic.testMax(0, 1)).to.equal(1);
            expect(await parallelLogic.testMax(1, 0)).to.equal(1);
        });
    });
});

