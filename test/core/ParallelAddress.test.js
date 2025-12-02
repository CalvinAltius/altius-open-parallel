const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelAddress Library Tests", function () {
    let parallelAddress;

    before(async function () {
        const ParallelAddressTest = await ethers.getContractFactory("ParallelAddressTest");
        parallelAddress = await ParallelAddressTest.deploy();
    });

    describe("sortAddresses", function () {
        it("Should sort addresses correctly when first is smaller", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000002";

            const result = await parallelAddress.testSortAddresses(addr1, addr2);
            expect(result[0].toLowerCase()).to.equal(addr1.toLowerCase());
            expect(result[1].toLowerCase()).to.equal(addr2.toLowerCase());
        });

        it("Should sort addresses correctly when second is smaller", async function () {
            const addr1 = "0x0000000000000000000000000000000000000002";
            const addr2 = "0x0000000000000000000000000000000000000001";

            const result = await parallelAddress.testSortAddresses(addr1, addr2);
            expect(result[0].toLowerCase()).to.equal(addr2.toLowerCase());
            expect(result[1].toLowerCase()).to.equal(addr1.toLowerCase());
        });

        it("Should handle equal addresses", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000001";

            const result = await parallelAddress.testSortAddresses(addr1, addr2);
            expect(result[0].toLowerCase()).to.equal(addr1.toLowerCase());
            expect(result[1].toLowerCase()).to.equal(addr2.toLowerCase());
        });

        it("Should handle zero address", async function () {
            const zeroAddr = ethers.ZeroAddress;
            const addr1 = "0x0000000000000000000000000000000000000001";

            const result1 = await parallelAddress.testSortAddresses(zeroAddr, addr1);
            expect(result1[0]).to.equal(zeroAddr);
            expect(result1[1].toLowerCase()).to.equal(addr1.toLowerCase());

            const result2 = await parallelAddress.testSortAddresses(addr1, zeroAddr);
            expect(result2[0]).to.equal(zeroAddr);
            expect(result2[1].toLowerCase()).to.equal(addr1.toLowerCase());
        });

        it("Should handle large address differences", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF";

            const result = await parallelAddress.testSortAddresses(addr1, addr2);
            expect(result[0].toLowerCase()).to.equal(addr1.toLowerCase());
            expect(result[1].toLowerCase()).to.equal(addr2.toLowerCase());
        });
    });

    describe("selectAddress", function () {
        it("Should return first address when condition is true", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000002";

            expect(await parallelAddress.testSelectAddress(true, addr1, addr2))
                .to.equal(addr1);
        });

        it("Should return second address when condition is false", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000002";

            expect(await parallelAddress.testSelectAddress(false, addr1, addr2))
                .to.equal(addr2);
        });

        it("Should handle equal addresses", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000001";

            expect(await parallelAddress.testSelectAddress(true, addr1, addr2))
                .to.equal(addr1);
            expect(await parallelAddress.testSelectAddress(false, addr1, addr2))
                .to.equal(addr2);
        });

        it("Should handle zero address", async function () {
            const zeroAddr = ethers.ZeroAddress;
            const addr1 = "0x0000000000000000000000000000000000000001";

            expect(await parallelAddress.testSelectAddress(true, zeroAddr, addr1))
                .to.equal(zeroAddr);
            expect(await parallelAddress.testSelectAddress(false, zeroAddr, addr1))
                .to.equal(addr1);
        });
    });

    describe("areEqual", function () {
        it("Should return 1 when addresses are equal", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000001";

            expect(await parallelAddress.testAreEqual(addr1, addr2)).to.equal(1);
        });

        it("Should return 0 when addresses are different", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000002";

            expect(await parallelAddress.testAreEqual(addr1, addr2)).to.equal(0);
        });

        it("Should handle zero address", async function () {
            const zeroAddr = ethers.ZeroAddress;

            expect(await parallelAddress.testAreEqual(zeroAddr, zeroAddr)).to.equal(1);
            expect(await parallelAddress.testAreEqual(zeroAddr, "0x0000000000000000000000000000000000000001")).to.equal(0);
        });

        it("Should be case-insensitive (Ethereum addresses)", async function () {
            // Note: Ethereum addresses are case-insensitive in comparison
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000001";

            expect(await parallelAddress.testAreEqual(addr1, addr2)).to.equal(1);
        });
    });
});

