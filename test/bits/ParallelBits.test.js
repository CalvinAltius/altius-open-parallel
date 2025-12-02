const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelBits Library Tests", function () {
    let parallelBits;

    before(async function () {
        const ParallelBitsTest = await ethers.getContractFactory("ParallelBitsTest");
        parallelBits = await ParallelBitsTest.deploy();
    });

    describe("mostSignificantBit", function () {
        it("Should return correct MSB position for powers of two", async function () {
            expect(await parallelBits.testMostSignificantBit(1)).to.equal(0);   // 2^0 = 1
            expect(await parallelBits.testMostSignificantBit(2)).to.equal(1);   // 2^1 = 2
            expect(await parallelBits.testMostSignificantBit(4)).to.equal(2);   // 2^2 = 4
            expect(await parallelBits.testMostSignificantBit(8)).to.equal(3);   // 2^3 = 8
            expect(await parallelBits.testMostSignificantBit(256)).to.equal(8);  // 2^8 = 256
        });

        it("Should return correct MSB position for non-powers of two", async function () {
            expect(await parallelBits.testMostSignificantBit(3)).to.equal(1);   // 0b11 -> MSB at position 1
            expect(await parallelBits.testMostSignificantBit(5)).to.equal(2);   // 0b101 -> MSB at position 2
            expect(await parallelBits.testMostSignificantBit(15)).to.equal(3);  // 0b1111 -> MSB at position 3
            expect(await parallelBits.testMostSignificantBit(100)).to.equal(6);  // 0b1100100 -> MSB at position 6
        });

        it("Should return 0 for zero input", async function () {
            expect(await parallelBits.testMostSignificantBit(0)).to.equal(0);
        });

        it("Should handle maximum uint256", async function () {
            const max = ethers.MaxUint256;
            const result = await parallelBits.testMostSignificantBit(max);
            expect(result).to.equal(255); // All bits set, MSB at position 255
        });

        it("Should handle large values", async function () {
            const large = 2n ** 200n;
            expect(await parallelBits.testMostSignificantBit(large)).to.equal(200);
        });
    });

    describe("popCount", function () {
        it("Should return 0 for zero", async function () {
            expect(await parallelBits.testPopCount(0)).to.equal(0);
        });

        it("Should return 1 for powers of two", async function () {
            expect(await parallelBits.testPopCount(1)).to.equal(1);   // 0b1
            expect(await parallelBits.testPopCount(2)).to.equal(1);   // 0b10
            expect(await parallelBits.testPopCount(4)).to.equal(1);   // 0b100
            expect(await parallelBits.testPopCount(256)).to.equal(1); // 0b100000000
        });

        it("Should return correct count for multiple bits", async function () {
            expect(await parallelBits.testPopCount(3)).to.equal(2);   // 0b11
            expect(await parallelBits.testPopCount(5)).to.equal(2);   // 0b101
            expect(await parallelBits.testPopCount(7)).to.equal(3);   // 0b111
            expect(await parallelBits.testPopCount(15)).to.equal(4);  // 0b1111
            expect(await parallelBits.testPopCount(255)).to.equal(8); // 0b11111111
        });

        it("Should handle maximum uint256", async function () {
            const max = ethers.MaxUint256;
            expect(await parallelBits.testPopCount(max)).to.equal(256); // All 256 bits set
        });

        it("Should handle alternating patterns", async function () {
            // 0x5555...5555 has every other bit set = 128 bits
            const pattern = 0x5555555555555555555555555555555555555555555555555555555555555555n;
            expect(await parallelBits.testPopCount(pattern)).to.equal(128);
        });
    });

    describe("leastSignificantBit", function () {
        it("Should return correct LSB position for powers of two", async function () {
            expect(await parallelBits.testLeastSignificantBit(1)).to.equal(0);   // 2^0 = 1
            expect(await parallelBits.testLeastSignificantBit(2)).to.equal(1);   // 2^1 = 2
            expect(await parallelBits.testLeastSignificantBit(4)).to.equal(2);   // 2^2 = 4
            expect(await parallelBits.testLeastSignificantBit(8)).to.equal(3);   // 2^3 = 8
            expect(await parallelBits.testLeastSignificantBit(256)).to.equal(8);  // 2^8 = 256
        });

        it("Should return correct LSB position for non-powers of two", async function () {
            expect(await parallelBits.testLeastSignificantBit(3)).to.equal(0);   // 0b11 -> LSB at position 0
            expect(await parallelBits.testLeastSignificantBit(6)).to.equal(1);   // 0b110 -> LSB at position 1
            expect(await parallelBits.testLeastSignificantBit(12)).to.equal(2);  // 0b1100 -> LSB at position 2
            expect(await parallelBits.testLeastSignificantBit(100)).to.equal(2); // 0b1100100 -> LSB at position 2
        });

        it("Should return 256 for zero input", async function () {
            expect(await parallelBits.testLeastSignificantBit(0)).to.equal(256);
        });

        it("Should handle maximum uint256", async function () {
            const max = ethers.MaxUint256;
            expect(await parallelBits.testLeastSignificantBit(max)).to.equal(0); // All bits set, LSB at position 0
        });

        it("Should handle values with single bit set", async function () {
            for (let i = 0; i < 10; i++) {
                const value = 2n ** BigInt(i);
                expect(await parallelBits.testLeastSignificantBit(value)).to.equal(i);
            }
        });
    });
});

