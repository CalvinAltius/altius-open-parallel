const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelErrors Library Tests", function () {
    let parallelErrors;

    before(async function () {
        const ParallelErrorsTest = await ethers.getContractFactory("ParallelErrorsTest");
        parallelErrors = await ParallelErrorsTest.deploy();
    });

    describe("requireNoBranch", function () {
        it("Should return 0 when condition is true", async function () {
            expect(await parallelErrors.testRequireNoBranch(true, 1)).to.equal(0);
            expect(await parallelErrors.testRequireNoBranch(true, 42)).to.equal(0);
            expect(await parallelErrors.testRequireNoBranch(true, ethers.MaxUint256)).to.equal(0);
        });

        it("Should return error code when condition is false", async function () {
            expect(await parallelErrors.testRequireNoBranch(false, 1)).to.equal(1);
            expect(await parallelErrors.testRequireNoBranch(false, 42)).to.equal(42);
            expect(await parallelErrors.testRequireNoBranch(false, 100)).to.equal(100);
        });

        it("Should handle zero error code", async function () {
            expect(await parallelErrors.testRequireNoBranch(true, 0)).to.equal(0);
            expect(await parallelErrors.testRequireNoBranch(false, 0)).to.equal(0);
        });
    });

    describe("clampAndFlag", function () {
        it("Should return value and 0 flag when value is within range", async function () {
            const result = await parallelErrors.testClampAndFlag(50, 100);
            expect(result[0]).to.equal(50);
            expect(result[1]).to.equal(0); // Not capped
        });

        it("Should clamp value and return 1 flag when value exceeds max", async function () {
            const result = await parallelErrors.testClampAndFlag(150, 100);
            expect(result[0]).to.equal(100);
            expect(result[1]).to.equal(1); // Was capped
        });

        it("Should handle equal values", async function () {
            const result = await parallelErrors.testClampAndFlag(100, 100);
            expect(result[0]).to.equal(100);
            expect(result[1]).to.equal(0); // Not capped (value == max is not considered capped)
        });

        it("Should handle zero values", async function () {
            const result = await parallelErrors.testClampAndFlag(0, 100);
            expect(result[0]).to.equal(0);
            expect(result[1]).to.equal(0);
        });

        it("Should handle maximum uint256", async function () {
            const max = ethers.MaxUint256;
            const result = await parallelErrors.testClampAndFlag(max, 100);
            expect(result[0]).to.equal(100);
            expect(result[1]).to.equal(1);
        });
    });

    describe("clampAndFlagRange", function () {
        it("Should return value and 0 flag when value is within range", async function () {
            const result = await parallelErrors.testClampAndFlagRange(50, 10, 100);
            expect(result[0]).to.equal(50);
            expect(result[1]).to.equal(0); // Not clamped
        });

        it("Should clamp to lower bound and return 1 flag when value is too small", async function () {
            const result = await parallelErrors.testClampAndFlagRange(5, 10, 100);
            expect(result[0]).to.equal(10);
            expect(result[1]).to.equal(1); // Was clamped
        });

        it("Should clamp to upper bound and return 1 flag when value is too large", async function () {
            const result = await parallelErrors.testClampAndFlagRange(150, 10, 100);
            expect(result[0]).to.equal(100);
            expect(result[1]).to.equal(1); // Was clamped
        });

        it("Should handle boundary values", async function () {
            const result1 = await parallelErrors.testClampAndFlagRange(10, 10, 100);
            expect(result1[0]).to.equal(10);
            expect(result1[1]).to.equal(0);

            const result2 = await parallelErrors.testClampAndFlagRange(100, 10, 100);
            expect(result2[0]).to.equal(100);
            expect(result2[1]).to.equal(0);
        });
    });

    describe("combineErrors", function () {
        it("Should return 0 when both errors are 0", async function () {
            expect(await parallelErrors.testCombineErrors(0, 0)).to.equal(0);
        });

        it("Should return first error when second is 0", async function () {
            expect(await parallelErrors.testCombineErrors(1, 0)).to.equal(1);
            expect(await parallelErrors.testCombineErrors(42, 0)).to.equal(42);
        });

        it("Should return second error when first is 0", async function () {
            expect(await parallelErrors.testCombineErrors(0, 2)).to.equal(2);
            expect(await parallelErrors.testCombineErrors(0, 100)).to.equal(100);
        });

        it("Should combine errors using bitwise OR", async function () {
            expect(await parallelErrors.testCombineErrors(1, 2)).to.equal(3);  // 0b01 | 0b10 = 0b11
            expect(await parallelErrors.testCombineErrors(1, 4)).to.equal(5);  // 0b001 | 0b100 = 0b101
            expect(await parallelErrors.testCombineErrors(3, 12)).to.equal(15); // 0b0011 | 0b1100 = 0b1111
        });
    });

    describe("hasError", function () {
        it("Should return 0 when error code is 0", async function () {
            expect(await parallelErrors.testHasError(0)).to.equal(0);
        });

        it("Should return 1 when error code is non-zero", async function () {
            expect(await parallelErrors.testHasError(1)).to.equal(1);
            expect(await parallelErrors.testHasError(42)).to.equal(1);
            expect(await parallelErrors.testHasError(ethers.MaxUint256)).to.equal(1);
        });
    });

    describe("validateRange", function () {
        it("Should return 0 when value is within range", async function () {
            expect(await parallelErrors.testValidateRange(50, 10, 100, 1)).to.equal(0);
            expect(await parallelErrors.testValidateRange(10, 10, 100, 1)).to.equal(0);
            expect(await parallelErrors.testValidateRange(100, 10, 100, 1)).to.equal(0);
        });

        it("Should return error code when value is below range", async function () {
            expect(await parallelErrors.testValidateRange(5, 10, 100, 1)).to.equal(1);
            expect(await parallelErrors.testValidateRange(0, 10, 100, 42)).to.equal(42);
        });

        it("Should return error code when value is above range", async function () {
            expect(await parallelErrors.testValidateRange(150, 10, 100, 1)).to.equal(1);
            expect(await parallelErrors.testValidateRange(200, 10, 100, 42)).to.equal(42);
        });
    });

    describe("validateEqual", function () {
        it("Should return 0 when values are equal", async function () {
            expect(await parallelErrors.testValidateEqual(42, 42, 1)).to.equal(0);
            expect(await parallelErrors.testValidateEqual(0, 0, 1)).to.equal(0);
            expect(await parallelErrors.testValidateEqual(ethers.MaxUint256, ethers.MaxUint256, 1)).to.equal(0);
        });

        it("Should return error code when values are not equal", async function () {
            expect(await parallelErrors.testValidateEqual(42, 43, 1)).to.equal(1);
            expect(await parallelErrors.testValidateEqual(0, 1, 42)).to.equal(42);
            expect(await parallelErrors.testValidateEqual(100, 200, 100)).to.equal(100);
        });
    });
});

