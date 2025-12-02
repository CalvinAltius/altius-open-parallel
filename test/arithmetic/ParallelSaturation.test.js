const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelSaturation Library Tests", function () {
    let parallelSaturation;

    before(async function () {
        const ParallelSaturationTest = await ethers.getContractFactory("ParallelSaturationTest");
        parallelSaturation = await ParallelSaturationTest.deploy();
    });

    describe("addSaturate", function () {
        it("Should add normally when no overflow", async function () {
            expect(await parallelSaturation.testAddSaturate(100, 200)).to.equal(300);
            expect(await parallelSaturation.testAddSaturate(0, 100)).to.equal(100);
            expect(await parallelSaturation.testAddSaturate(100, 0)).to.equal(100);
        });

        it("Should saturate at MAX on overflow", async function () {
            const max = ethers.MaxUint256;
            expect(await parallelSaturation.testAddSaturate(max, 1)).to.equal(max);
            expect(await parallelSaturation.testAddSaturate(max, max)).to.equal(max);
            expect(await parallelSaturation.testAddSaturate(max - 1n, 2)).to.equal(max);
        });

        it("Should handle zero values", async function () {
            expect(await parallelSaturation.testAddSaturate(0, 0)).to.equal(0);
            expect(await parallelSaturation.testAddSaturate(0, 100)).to.equal(100);
            expect(await parallelSaturation.testAddSaturate(100, 0)).to.equal(100);
        });

        it("Should handle large values near overflow", async function () {
            const large = ethers.MaxUint256 - 100n;
            expect(await parallelSaturation.testAddSaturate(large, 50)).to.equal(large + 50n);
            expect(await parallelSaturation.testAddSaturate(large, 101)).to.equal(ethers.MaxUint256);
        });
    });

    describe("subFloor", function () {
        it("Should subtract normally when no underflow", async function () {
            expect(await parallelSaturation.testSubFloor(100, 50)).to.equal(50);
            expect(await parallelSaturation.testSubFloor(100, 0)).to.equal(100);
            expect(await parallelSaturation.testSubFloor(100, 100)).to.equal(0);
        });

        it("Should floor at zero on underflow", async function () {
            expect(await parallelSaturation.testSubFloor(50, 100)).to.equal(0);
            expect(await parallelSaturation.testSubFloor(0, 1)).to.equal(0);
            expect(await parallelSaturation.testSubFloor(0, ethers.MaxUint256)).to.equal(0);
        });

        it("Should handle zero values", async function () {
            expect(await parallelSaturation.testSubFloor(0, 0)).to.equal(0);
            expect(await parallelSaturation.testSubFloor(100, 0)).to.equal(100);
        });

        it("Should handle large values", async function () {
            const large = ethers.MaxUint256;
            expect(await parallelSaturation.testSubFloor(large, 0)).to.equal(large);
            expect(await parallelSaturation.testSubFloor(large, 1)).to.equal(large - 1n);
            expect(await parallelSaturation.testSubFloor(large, large)).to.equal(0);
        });
    });

    describe("mulSaturate", function () {
        it("Should multiply normally when no overflow", async function () {
            expect(await parallelSaturation.testMulSaturate(10, 20)).to.equal(200);
            expect(await parallelSaturation.testMulSaturate(0, 100)).to.equal(0);
            expect(await parallelSaturation.testMulSaturate(100, 0)).to.equal(0);
            expect(await parallelSaturation.testMulSaturate(1, 100)).to.equal(100);
        });

        it("Should saturate at MAX on overflow", async function () {
            const max = ethers.MaxUint256;
            expect(await parallelSaturation.testMulSaturate(max, 2)).to.equal(max);
            expect(await parallelSaturation.testMulSaturate(max, max)).to.equal(max);
            
            // Test with values that would overflow
            const sqrtMax = BigInt(Math.floor(Math.sqrt(Number(max))));
            expect(await parallelSaturation.testMulSaturate(sqrtMax + 1n, sqrtMax + 1n)).to.equal(max);
        });

        it("Should handle zero values", async function () {
            expect(await parallelSaturation.testMulSaturate(0, 0)).to.equal(0);
            expect(await parallelSaturation.testMulSaturate(0, 100)).to.equal(0);
            expect(await parallelSaturation.testMulSaturate(100, 0)).to.equal(0);
        });

        it("Should handle one values", async function () {
            expect(await parallelSaturation.testMulSaturate(1, 100)).to.equal(100);
            expect(await parallelSaturation.testMulSaturate(100, 1)).to.equal(100);
            expect(await parallelSaturation.testMulSaturate(1, 1)).to.equal(1);
        });
    });

    describe("incrementSaturate", function () {
        it("Should increment normally when not at MAX", async function () {
            expect(await parallelSaturation.testIncrementSaturate(100)).to.equal(101);
            expect(await parallelSaturation.testIncrementSaturate(0)).to.equal(1);
            expect(await parallelSaturation.testIncrementSaturate(1)).to.equal(2);
        });

        it("Should saturate at MAX when already at MAX", async function () {
            const max = ethers.MaxUint256;
            expect(await parallelSaturation.testIncrementSaturate(max)).to.equal(max);
        });

        it("Should handle values near MAX", async function () {
            const nearMax = ethers.MaxUint256 - 1n;
            expect(await parallelSaturation.testIncrementSaturate(nearMax)).to.equal(ethers.MaxUint256);
        });
    });

    describe("decrementFloor", function () {
        it("Should decrement normally when not at zero", async function () {
            expect(await parallelSaturation.testDecrementFloor(100)).to.equal(99);
            expect(await parallelSaturation.testDecrementFloor(1)).to.equal(0);
            expect(await parallelSaturation.testDecrementFloor(2)).to.equal(1);
        });

        it("Should floor at zero when already at zero", async function () {
            expect(await parallelSaturation.testDecrementFloor(0)).to.equal(0);
        });

        it("Should handle large values", async function () {
            const large = ethers.MaxUint256;
            expect(await parallelSaturation.testDecrementFloor(large)).to.equal(large - 1n);
        });
    });
});

