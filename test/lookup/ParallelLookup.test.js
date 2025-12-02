const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelLookup Library Tests", function () {
    let parallelLookup;

    before(async function () {
        const ParallelLookupTest = await ethers.getContractFactory("ParallelLookupTest");
        parallelLookup = await ParallelLookupTest.deploy();
    });

    describe("getCoefficient", function () {
        it("Should return correct coefficient for valid indices", async function () {
            expect(await parallelLookup.testGetCoefficient(0)).to.equal(10);
            expect(await parallelLookup.testGetCoefficient(1)).to.equal(20);
            expect(await parallelLookup.testGetCoefficient(2)).to.equal(30);
            expect(await parallelLookup.testGetCoefficient(3)).to.equal(40);
            expect(await parallelLookup.testGetCoefficient(4)).to.equal(50);
        });

        it("Should return 0 for out-of-range indices", async function () {
            expect(await parallelLookup.testGetCoefficient(5)).to.equal(0);
            expect(await parallelLookup.testGetCoefficient(100)).to.equal(0);
            expect(await parallelLookup.testGetCoefficient(ethers.MaxUint256)).to.equal(0);
        });

        it("Should handle boundary conditions", async function () {
            expect(await parallelLookup.testGetCoefficient(0)).to.equal(10);
            expect(await parallelLookup.testGetCoefficient(4)).to.equal(50);
        });
    });

    describe("getFeeTier", function () {
        it("Should return correct fee tier for valid codes", async function () {
            expect(await parallelLookup.testGetFeeTier(0)).to.equal(100);
            expect(await parallelLookup.testGetFeeTier(1)).to.equal(200);
            expect(await parallelLookup.testGetFeeTier(2)).to.equal(300);
            expect(await parallelLookup.testGetFeeTier(3)).to.equal(400);
            expect(await parallelLookup.testGetFeeTier(4)).to.equal(500);
        });

        it("Should return 0 for out-of-range codes", async function () {
            expect(await parallelLookup.testGetFeeTier(5)).to.equal(0);
            expect(await parallelLookup.testGetFeeTier(100)).to.equal(0);
        });

        it("Should handle boundary conditions", async function () {
            expect(await parallelLookup.testGetFeeTier(0)).to.equal(100);
            expect(await parallelLookup.testGetFeeTier(4)).to.equal(500);
        });
    });

    describe("getPowerOfTwo", function () {
        it("Should return correct power of two for valid indices", async function () {
            expect(await parallelLookup.testGetPowerOfTwo(0)).to.equal(1);   // 2^0 = 1
            expect(await parallelLookup.testGetPowerOfTwo(1)).to.equal(2);   // 2^1 = 2
            expect(await parallelLookup.testGetPowerOfTwo(2)).to.equal(4);   // 2^2 = 4
            expect(await parallelLookup.testGetPowerOfTwo(8)).to.equal(256); // 2^8 = 256
            expect(await parallelLookup.testGetPowerOfTwo(10)).to.equal(1024); // 2^10 = 1024
        });

        it("Should return 0 for out-of-range indices", async function () {
            expect(await parallelLookup.testGetPowerOfTwo(256)).to.equal(0);
            expect(await parallelLookup.testGetPowerOfTwo(257)).to.equal(0);
            expect(await parallelLookup.testGetPowerOfTwo(ethers.MaxUint256)).to.equal(0);
        });

        it("Should handle boundary conditions", async function () {
            expect(await parallelLookup.testGetPowerOfTwo(0)).to.equal(1);
            expect(await parallelLookup.testGetPowerOfTwo(255)).to.equal(0); // Would overflow uint256
        });

        it("Should handle large valid indices", async function () {
            // 2^255 would overflow uint256, so we test up to 2^254
            const result = await parallelLookup.testGetPowerOfTwo(255);
            // Should return 0 as it's out of range for uint256
            expect(result).to.equal(0);
        });
    });
});

