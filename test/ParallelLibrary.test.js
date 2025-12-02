const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("OpenParallel Library Tests", function () {
    let parallelLogic, parallelMath, parallelAddress;
    let parallelSaturation, parallelString, parallelLookup, parallelBits, parallelErrors;

    before(async function () {
        // Deploy test contracts that use the libraries
        // Hardhat automatically finds contracts in subdirectories
        const ParallelLogicTest = await ethers.getContractFactory("ParallelLogicTest");
        const ParallelMathTest = await ethers.getContractFactory("ParallelMathTest");
        const ParallelAddressTest = await ethers.getContractFactory("ParallelAddressTest");
        const ParallelSaturationTest = await ethers.getContractFactory("ParallelSaturationTest");
        const ParallelStringTest = await ethers.getContractFactory("ParallelStringTest");
        const ParallelLookupTest = await ethers.getContractFactory("ParallelLookupTest");
        const ParallelBitsTest = await ethers.getContractFactory("ParallelBitsTest");
        const ParallelErrorsTest = await ethers.getContractFactory("ParallelErrorsTest");

        parallelLogic = await ParallelLogicTest.deploy();
        parallelMath = await ParallelMathTest.deploy();
        parallelAddress = await ParallelAddressTest.deploy();
        parallelSaturation = await ParallelSaturationTest.deploy();
        parallelString = await ParallelStringTest.deploy();
        parallelLookup = await ParallelLookupTest.deploy();
        parallelBits = await ParallelBitsTest.deploy();
        parallelErrors = await ParallelErrorsTest.deploy();
    });

    describe("ParallelLogic", function () {
        it("Should select correct value based on condition", async function () {
            expect(await parallelLogic.testSelect(true, 100, 50)).to.equal(100);
            expect(await parallelLogic.testSelect(false, 100, 50)).to.equal(50);
        });

        it("Should conditionally swap values", async function () {
            const result1 = await parallelLogic.testConditionalSwap(true, 10, 20);
            expect(result1[0]).to.equal(20);
            expect(result1[1]).to.equal(10);

            const result2 = await parallelLogic.testConditionalSwap(false, 10, 20);
            expect(result2[0]).to.equal(10);
            expect(result2[1]).to.equal(20);
        });

        it("Should return minimum value", async function () {
            expect(await parallelLogic.testMin(10, 20)).to.equal(10);
            expect(await parallelLogic.testMin(20, 10)).to.equal(10);
            expect(await parallelLogic.testMin(15, 15)).to.equal(15);
        });

        it("Should return maximum value", async function () {
            expect(await parallelLogic.testMax(10, 20)).to.equal(20);
            expect(await parallelLogic.testMax(20, 10)).to.equal(20);
            expect(await parallelLogic.testMax(15, 15)).to.equal(15);
        });
    });

    describe("ParallelMath", function () {
        it("Should return absolute value", async function () {
            expect(await parallelMath.testAbs(100)).to.equal(100);
            expect(await parallelMath.testAbs(-100)).to.equal(100);
            expect(await parallelMath.testAbs(0)).to.equal(0);
        });

        it("Should clamp values correctly", async function () {
            expect(await parallelMath.testClamp(50, 10, 100)).to.equal(50);
            expect(await parallelMath.testClamp(5, 10, 100)).to.equal(10);
            expect(await parallelMath.testClamp(150, 10, 100)).to.equal(100);
        });

        it("Should calculate average correctly", async function () {
            expect(await parallelMath.testAverage(10, 20)).to.equal(15);
            expect(await parallelMath.testAverage(100, 200)).to.equal(150);
            expect(await parallelMath.testAverage(5, 5)).to.equal(5);
        });

        it("Should check if value is in range", async function () {
            expect(await parallelMath.testInRange(50, 10, 100)).to.equal(1);
            expect(await parallelMath.testInRange(5, 10, 100)).to.equal(0);
            expect(await parallelMath.testInRange(150, 10, 100)).to.equal(0);
        });
    });

    describe("ParallelAddress", function () {
        it("Should sort addresses correctly", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000002";

            const result1 = await parallelAddress.testSortAddresses(addr1, addr2);
            expect(result1[0].toLowerCase()).to.equal(addr1.toLowerCase());
            expect(result1[1].toLowerCase()).to.equal(addr2.toLowerCase());

            const result2 = await parallelAddress.testSortAddresses(addr2, addr1);
            expect(result2[0].toLowerCase()).to.equal(addr1.toLowerCase());
            expect(result2[1].toLowerCase()).to.equal(addr2.toLowerCase());
        });

        it("Should select address based on condition", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000002";

            expect(await parallelAddress.testSelectAddress(true, addr1, addr2))
                .to.equal(addr1);
            expect(await parallelAddress.testSelectAddress(false, addr1, addr2))
                .to.equal(addr2);
        });

        it("Should check address equality", async function () {
            const addr1 = "0x0000000000000000000000000000000000000001";
            const addr2 = "0x0000000000000000000000000000000000000002";

            expect(await parallelAddress.testAreEqual(addr1, addr1)).to.equal(1);
            expect(await parallelAddress.testAreEqual(addr1, addr2)).to.equal(0);
        });
    });

    describe("ParallelSaturation", function () {
        it("Should add with saturation", async function () {
            const maxUint = ethers.MaxUint256;
            expect(await parallelSaturation.testAddSaturate(100, 200)).to.equal(300);
            expect(await parallelSaturation.testAddSaturate(maxUint, 1)).to.equal(maxUint);
            expect(await parallelSaturation.testAddSaturate(maxUint, maxUint)).to.equal(maxUint);
        });

        it("Should subtract with floor at zero", async function () {
            expect(await parallelSaturation.testSubFloor(100, 50)).to.equal(50);
            expect(await parallelSaturation.testSubFloor(50, 100)).to.equal(0);
            expect(await parallelSaturation.testSubFloor(0, 10)).to.equal(0);
        });

        it("Should multiply with saturation", async function () {
            const maxUint = ethers.MaxUint256;
            expect(await parallelSaturation.testMulSaturate(10, 20)).to.equal(200);
            expect(await parallelSaturation.testMulSaturate(maxUint, 2)).to.equal(maxUint);
        });

        it("Should increment with saturation", async function () {
            const maxUint = ethers.MaxUint256;
            expect(await parallelSaturation.testIncrementSaturate(100)).to.equal(101);
            expect(await parallelSaturation.testIncrementSaturate(maxUint)).to.equal(maxUint);
        });

        it("Should decrement with floor at zero", async function () {
            expect(await parallelSaturation.testDecrementFloor(100)).to.equal(99);
            expect(await parallelSaturation.testDecrementFloor(1)).to.equal(0);
            expect(await parallelSaturation.testDecrementFloor(0)).to.equal(0);
        });
    });

    describe("ParallelString", function () {
        it("Should convert to lowercase", async function () {
            expect(await parallelString.testToLower(65)).to.equal(97); // 'A' -> 'a'
            expect(await parallelString.testToLower(90)).to.equal(122); // 'Z' -> 'z'
            expect(await parallelString.testToLower(97)).to.equal(97); // 'a' stays 'a'
            expect(await parallelString.testToLower(48)).to.equal(48); // '0' stays '0'
        });

        it("Should convert to uppercase", async function () {
            expect(await parallelString.testToUpper(97)).to.equal(65); // 'a' -> 'A'
            expect(await parallelString.testToUpper(122)).to.equal(90); // 'z' -> 'Z'
            expect(await parallelString.testToUpper(65)).to.equal(65); // 'A' stays 'A'
        });

        it("Should check if digit", async function () {
            expect(await parallelString.testIsDigit(48)).to.equal(1); // '0'
            expect(await parallelString.testIsDigit(57)).to.equal(1); // '9'
            expect(await parallelString.testIsDigit(65)).to.equal(0); // 'A'
        });

        it("Should convert hex char to uint", async function () {
            expect(await parallelString.testHexCharToUint(48)).to.equal(0); // '0'
            expect(await parallelString.testHexCharToUint(57)).to.equal(9); // '9'
            expect(await parallelString.testHexCharToUint(65)).to.equal(10); // 'A'
            expect(await parallelString.testHexCharToUint(70)).to.equal(15); // 'F'
            expect(await parallelString.testHexCharToUint(97)).to.equal(10); // 'a'
            expect(await parallelString.testHexCharToUint(102)).to.equal(15); // 'f'
        });
    });

    describe("ParallelLookup", function () {
        it("Should get coefficient from lookup table", async function () {
            expect(await parallelLookup.testGetCoefficient(0)).to.equal(10);
            expect(await parallelLookup.testGetCoefficient(1)).to.equal(20);
            expect(await parallelLookup.testGetCoefficient(2)).to.equal(30);
            expect(await parallelLookup.testGetCoefficient(3)).to.equal(40);
            expect(await parallelLookup.testGetCoefficient(4)).to.equal(50);
            expect(await parallelLookup.testGetCoefficient(5)).to.equal(0); // Out of range
        });

        it("Should get fee tier", async function () {
            expect(await parallelLookup.testGetFeeTier(0)).to.equal(100);
            expect(await parallelLookup.testGetFeeTier(1)).to.equal(200);
            expect(await parallelLookup.testGetFeeTier(4)).to.equal(500);
        });

        it("Should get power of two", async function () {
            expect(await parallelLookup.testGetPowerOfTwo(0)).to.equal(1);
            expect(await parallelLookup.testGetPowerOfTwo(1)).to.equal(2);
            expect(await parallelLookup.testGetPowerOfTwo(8)).to.equal(256);
        });
    });

    describe("ParallelBits", function () {
        it("Should find most significant bit", async function () {
            expect(await parallelBits.testMostSignificantBit(1)).to.equal(0);
            expect(await parallelBits.testMostSignificantBit(2)).to.equal(1);
            expect(await parallelBits.testMostSignificantBit(256)).to.equal(8);
            expect(await parallelBits.testMostSignificantBit(0)).to.equal(0);
        });

        it("Should count set bits (popCount)", async function () {
            expect(await parallelBits.testPopCount(0)).to.equal(0);
            expect(await parallelBits.testPopCount(1)).to.equal(1);
            expect(await parallelBits.testPopCount(3)).to.equal(2); // 0b11
            expect(await parallelBits.testPopCount(255)).to.equal(8); // 0b11111111
        });

        it("Should find least significant bit", async function () {
            expect(await parallelBits.testLeastSignificantBit(1)).to.equal(0);
            expect(await parallelBits.testLeastSignificantBit(2)).to.equal(1);
            expect(await parallelBits.testLeastSignificantBit(4)).to.equal(2);
            expect(await parallelBits.testLeastSignificantBit(0)).to.equal(256); // Invalid
        });
    });

    describe("ParallelErrors", function () {
        it("Should return error code if condition is false", async function () {
            expect(await parallelErrors.testRequireNoBranch(true, 1)).to.equal(0);
            expect(await parallelErrors.testRequireNoBranch(false, 1)).to.equal(1);
            expect(await parallelErrors.testRequireNoBranch(false, 42)).to.equal(42);
        });

        it("Should clamp and flag", async function () {
            const result1 = await parallelErrors.testClampAndFlag(50, 100);
            expect(result1[0]).to.equal(50);
            expect(result1[1]).to.equal(0); // Not capped

            const result2 = await parallelErrors.testClampAndFlag(150, 100);
            expect(result2[0]).to.equal(100);
            expect(result2[1]).to.equal(1); // Was capped
        });

        it("Should combine errors", async function () {
            expect(await parallelErrors.testCombineErrors(0, 0)).to.equal(0);
            expect(await parallelErrors.testCombineErrors(1, 0)).to.equal(1);
            expect(await parallelErrors.testCombineErrors(0, 2)).to.equal(2);
            expect(await parallelErrors.testCombineErrors(1, 2)).to.equal(3); // Bitwise OR
        });

        it("Should check if error occurred", async function () {
            expect(await parallelErrors.testHasError(0)).to.equal(0);
            expect(await parallelErrors.testHasError(1)).to.equal(1);
            expect(await parallelErrors.testHasError(42)).to.equal(1);
        });

        it("Should validate range", async function () {
            expect(await parallelErrors.testValidateRange(50, 10, 100, 1)).to.equal(0);
            expect(await parallelErrors.testValidateRange(5, 10, 100, 1)).to.equal(1);
            expect(await parallelErrors.testValidateRange(150, 10, 100, 1)).to.equal(1);
        });

        it("Should validate equality", async function () {
            expect(await parallelErrors.testValidateEqual(10, 10, 1)).to.equal(0);
            expect(await parallelErrors.testValidateEqual(10, 20, 1)).to.equal(1);
        });
    });
});

