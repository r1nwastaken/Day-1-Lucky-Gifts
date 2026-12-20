--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const formatNumber = require(ReplicatedStorage.Shared.utilities.formatNumber)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("formatNumber", function()
	it("leaves numbers below a thousand as they are", function()
		expect(formatNumber(0)).toBe("0")
		expect(formatNumber(999)).toBe("999")
	end)

	it("separates thousands", function()
		expect(formatNumber(1000)).toBe("1,000")
		expect(formatNumber(123456)).toBe("123,456")
		expect(formatNumber(1234567)).toBe("1,234,567")
	end)

	it("keeps the minus", function()
		expect(formatNumber(-100)).toBe("-100")
		expect(formatNumber(-1000)).toBe("-1,000")
	end)
end)
