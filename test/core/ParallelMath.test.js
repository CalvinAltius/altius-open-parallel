const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelMath Library Tests", function () {
    let parallelMath;

    before(async function () {
        const ParallelMathTest = await ethers.getContractFactory("ParallelMathTest");
        parallelMath = await ParallelMathTest.deploy();
    });

    describe("abs", function () {
        it("Should return positive value for positive input", async function () {
            expect(await parallelMath.testAbs(100)).to.equal(100);
            expect(await parallelMath.testAbs(1)).to.equal(1);
            expect(await parallelMath.testAbs(ethers.MaxInt256)).to.equal(ethers.MaxInt256);
        });

        it("Should return positive value for negative input", async function () {
            expect(await parallelMath.testAbs(-100)).to.equal(100);
            expect(await parallelMath.testAbs(-1)).to.equal(1);
            expect(await parallelMath.testAbs(ethers.MinInt256)).to.equal(ethers.MaxInt256 + 1n);
        });

        it("Should return zero for zero input", async function () {
            expect(await parallelMath.testAbs(0)).to.equal(0);
        });

        it("Should handle boundary values", async function () {
            const maxInt = ethers.MaxInt256;
            const result = await parallelMath.testAbs(maxInt);
            expect(result).to.equal(maxInt);
        });
    });

    describe("clamp", function () {
        it("Should return value when within bounds", async function () {
            expect(await parallelMath.testClamp(50, 10, 100)).to.equal(50);
            expect(await parallelMath.testClamp(10, 10, 100)).to.equal(10);
            expect(await parallelMath.testClamp(100, 10, 100)).to.equal(100);
        });

        it("Should clamp to lower bound when value is too small", async function () {
            expect(await parallelMath.testClamp(5, 10, 100)).to.equal(10);
            expect(await parallelMath.testClamp(0, 10, 100)).to.equal(10);
            expect(await parallelMath.testClamp(9, 10, 100)).to.equal(10);
        });

        it("Should clamp to upper bound when value is too large", async function () {
            expect(await parallelMath.testClamp(150, 10, 100)).to.equal(100);
            expect(await parallelMath.testClamp(101, 10, 100)).to.equal(100);
            expect(await parallelMath.testClamp(ethers.MaxUint256, 10, 100)).to.equal(100);
        });

        it("Should handle equal bounds", async function () {
            expect(await parallelMath.testClamp(50, 50, 50)).to.equal(50);
            expect(await parallelMath.testClamp(49, 50, 50)).to.equal(50);
            expect(await parallelMath.testClamp(51, 50, 50)).to.equal(50);
        });

        it("Should handle zero bounds", async function () {
            expect(await parallelMath.testClamp(50, 0, 100)).to.equal(50);
            expect(await parallelMath.testClamp(0, 0, 100)).to.equal(0);
            expect(await parallelMath.testClamp(-1, 0, 100)).to.equal(0);
        });
    });

    describe("average", function () {
        it("Should calculate average of two values correctly", async function () {
            expect(await parallelMath.testAverage(10, 20)).to.equal(15);
            expect(await parallelMath.testAverage(100, 200)).to.equal(150);
            expect(await parallelMath.testAverage(0, 100)).to.equal(50);
        });

        it("Should handle equal values", async function () {
            expect(await parallelMath.testAverage(5, 5)).to.equal(5);
            expect(await parallelMath.testAverage(0, 0)).to.equal(0);
            expect(await parallelMath.testAverage(100, 100)).to.equal(100);
        });

        it("Should handle odd sums correctly (rounds down)", async function () {
            expect(await parallelMath.testAverage(1, 2)).to.equal(1); // (1+2)/2 = 1.5 -> 1
            expect(await parallelMath.testAverage(3, 4)).to.equal(3); // (3+4)/2 = 3.5 -> 3
            expect(await parallelMath.testAverage(99, 100)).to.equal(99); // (99+100)/2 = 99.5 -> 99
        });

        it("Should handle large values without overflow", async function () {
            const large1 = ethers.MaxUint256;
            const large2 = ethers.MaxUint256 - 100n;
            const result = await parallelMath.testAverage(large1, large2);
            // Should not overflow and return a reasonable average
            expect(result).to.be.gte(large2);
        });

        it("Should handle zero values", async function () {
            expect(await parallelMath.testAverage(0, 100)).to.equal(50);
            expect(await parallelMath.testAverage(100, 0)).to.equal(50);
        });
    });

    describe("inRange", function () {
        it("Should return 1 when value is within range", async function () {
            expect(await parallelMath.testInRange(50, 10, 100)).to.equal(1);
            expect(await parallelMath.testInRange(10, 10, 100)).to.equal(1);
            expect(await parallelMath.testInRange(100, 10, 100)).to.equal(1);
        });

        it("Should return 0 when value is below range", async function () {
            expect(await parallelMath.testInRange(5, 10, 100)).to.equal(0);
            expect(await parallelMath.testInRange(0, 10, 100)).to.equal(0);
            expect(await parallelMath.testInRange(9, 10, 100)).to.equal(0);
        });

        it("Should return 0 when value is above range", async function () {
            expect(await parallelMath.testInRange(150, 10, 100)).to.equal(0);
            expect(await parallelMath.testInRange(101, 10, 100)).to.equal(0);
            expect(await parallelMath.testInRange(ethers.MaxUint256, 10, 100)).to.equal(0);
        });

        it("Should handle equal bounds", async function () {
            expect(await parallelMath.testInRange(50, 50, 50)).to.equal(1);
            expect(await parallelMath.testInRange(49, 50, 50)).to.equal(0);
            expect(await parallelMath.testInRange(51, 50, 50)).to.equal(0);
        });

        it("Should handle zero bounds", async function () {
            expect(await parallelMath.testInRange(0, 0, 100)).to.equal(1);
            expect(await parallelMath.testInRange(50, 0, 100)).to.equal(1);
            expect(await parallelMath.testInRange(100, 0, 100)).to.equal(1);
        });
    });
});

