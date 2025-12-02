const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ParallelString Library Tests", function () {
    let parallelString;

    before(async function () {
        const ParallelStringTest = await ethers.getContractFactory("ParallelStringTest");
        parallelString = await ParallelStringTest.deploy();
    });

    describe("toLower", function () {
        it("Should convert uppercase letters to lowercase", async function () {
            expect(await parallelString.testToLower(65)).to.equal(97);  // 'A' -> 'a'
            expect(await parallelString.testToLower(90)).to.equal(122); // 'Z' -> 'z'
            expect(await parallelString.testToLower(66)).to.equal(98);  // 'B' -> 'b'
        });

        it("Should leave lowercase letters unchanged", async function () {
            expect(await parallelString.testToLower(97)).to.equal(97);  // 'a' -> 'a'
            expect(await parallelString.testToLower(122)).to.equal(122); // 'z' -> 'z'
        });

        it("Should leave non-letters unchanged", async function () {
            expect(await parallelString.testToLower(48)).to.equal(48);  // '0' -> '0'
            expect(await parallelString.testToLower(57)).to.equal(57);  // '9' -> '9'
            expect(await parallelString.testToLower(32)).to.equal(32);  // ' ' -> ' '
        });
    });

    describe("toUpper", function () {
        it("Should convert lowercase letters to uppercase", async function () {
            expect(await parallelString.testToUpper(97)).to.equal(65);  // 'a' -> 'A'
            expect(await parallelString.testToUpper(122)).to.equal(90); // 'z' -> 'Z'
            expect(await parallelString.testToUpper(98)).to.equal(66);  // 'b' -> 'B'
        });

        it("Should leave uppercase letters unchanged", async function () {
            expect(await parallelString.testToUpper(65)).to.equal(65);  // 'A' -> 'A'
            expect(await parallelString.testToUpper(90)).to.equal(90);  // 'Z' -> 'Z'
        });

        it("Should leave non-letters unchanged", async function () {
            expect(await parallelString.testToUpper(48)).to.equal(48);  // '0' -> '0'
            expect(await parallelString.testToUpper(57)).to.equal(57);  // '9' -> '9'
        });
    });

    describe("isDigit", function () {
        it("Should return 1 for digit characters", async function () {
            expect(await parallelString.testIsDigit(48)).to.equal(1);  // '0'
            expect(await parallelString.testIsDigit(57)).to.equal(1);  // '9'
            expect(await parallelString.testIsDigit(53)).to.equal(1);  // '5'
        });

        it("Should return 0 for non-digit characters", async function () {
            expect(await parallelString.testIsDigit(47)).to.equal(0);  // '/'
            expect(await parallelString.testIsDigit(58)).to.equal(0);  // ':'
            expect(await parallelString.testIsDigit(65)).to.equal(0);  // 'A'
            expect(await parallelString.testIsDigit(97)).to.equal(0);  // 'a'
        });
    });

    describe("isLetter", function () {
        it("Should return 1 for uppercase letters", async function () {
            expect(await parallelString.testIsLetter(65)).to.equal(1);  // 'A'
            expect(await parallelString.testIsLetter(90)).to.equal(1);  // 'Z'
        });

        it("Should return 1 for lowercase letters", async function () {
            expect(await parallelString.testIsLetter(97)).to.equal(1);  // 'a'
            expect(await parallelString.testIsLetter(122)).to.equal(1);  // 'z'
        });

        it("Should return 0 for non-letters", async function () {
            expect(await parallelString.testIsLetter(48)).to.equal(0);  // '0'
            expect(await parallelString.testIsLetter(64)).to.equal(0);  // '@'
            expect(await parallelString.testIsLetter(91)).to.equal(0);  // '['
            expect(await parallelString.testIsLetter(96)).to.equal(0);  // '`'
            expect(await parallelString.testIsLetter(123)).to.equal(0);  // '{'
        });
    });

    describe("hexCharToUint", function () {
        it("Should convert digit characters correctly", async function () {
            expect(await parallelString.testHexCharToUint(48)).to.equal(0);  // '0'
            expect(await parallelString.testHexCharToUint(57)).to.equal(9);  // '9'
            expect(await parallelString.testHexCharToUint(53)).to.equal(5);  // '5'
        });

        it("Should convert uppercase hex characters correctly", async function () {
            expect(await parallelString.testHexCharToUint(65)).to.equal(10);  // 'A'
            expect(await parallelString.testHexCharToUint(70)).to.equal(15);  // 'F'
            expect(await parallelString.testHexCharToUint(66)).to.equal(11);  // 'B'
        });

        it("Should convert lowercase hex characters correctly", async function () {
            expect(await parallelString.testHexCharToUint(97)).to.equal(10);  // 'a'
            expect(await parallelString.testHexCharToUint(102)).to.equal(15);  // 'f'
            expect(await parallelString.testHexCharToUint(98)).to.equal(11);  // 'b'
        });

        it("Should return 0 for invalid hex characters", async function () {
            expect(await parallelString.testHexCharToUint(47)).to.equal(0);  // '/'
            expect(await parallelString.testHexCharToUint(58)).to.equal(0);  // ':'
            expect(await parallelString.testHexCharToUint(64)).to.equal(0);  // '@'
            expect(await parallelString.testHexCharToUint(71)).to.equal(0);  // 'G'
            expect(await parallelString.testHexCharToUint(96)).to.equal(0);  // '`'
            expect(await parallelString.testHexCharToUint(103)).to.equal(0);  // 'g'
        });
    });

    describe("isHexChar", function () {
        it("Should return 1 for valid hex characters", async function () {
            expect(await parallelString.testIsHexChar(48)).to.equal(1);  // '0'
            expect(await parallelString.testIsHexChar(57)).to.equal(1);  // '9'
            expect(await parallelString.testIsHexChar(65)).to.equal(1);  // 'A'
            expect(await parallelString.testIsHexChar(70)).to.equal(1);  // 'F'
            expect(await parallelString.testIsHexChar(97)).to.equal(1);  // 'a'
            expect(await parallelString.testIsHexChar(102)).to.equal(1);  // 'f'
        });

        it("Should return 0 for invalid hex characters", async function () {
            expect(await parallelString.testIsHexChar(47)).to.equal(0);  // '/'
            expect(await parallelString.testIsHexChar(58)).to.equal(0);  // ':'
            expect(await parallelString.testIsHexChar(71)).to.equal(0);  // 'G'
            expect(await parallelString.testIsHexChar(103)).to.equal(0);  // 'g'
        });
    });

    describe("isWhitespace", function () {
        it("Should return 1 for whitespace characters", async function () {
            expect(await parallelString.testIsWhitespace(32)).to.equal(1);  // ' ' (space)
            expect(await parallelString.testIsWhitespace(9)).to.equal(1);   // '\t' (tab)
            expect(await parallelString.testIsWhitespace(10)).to.equal(1);   // '\n' (newline)
            expect(await parallelString.testIsWhitespace(13)).to.equal(1);  // '\r' (carriage return)
        });

        it("Should return 0 for non-whitespace characters", async function () {
            expect(await parallelString.testIsWhitespace(48)).to.equal(0);  // '0'
            expect(await parallelString.testIsWhitespace(65)).to.equal(0);  // 'A'
            expect(await parallelString.testIsWhitespace(97)).to.equal(0);  // 'a'
        });
    });
});

