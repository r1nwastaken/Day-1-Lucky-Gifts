--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const formatTime = require(ReplicatedStorage.Shared.utilities.formatTime)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("formatTime", function()
	it("pads the seconds", function()
		expect(formatTime(7)).toBe("0:07")
		expect(formatTime(0)).toBe("0:00")
	end)

	it("splits minutes from seconds", function()
		expect(formatTime(10)).toBe("0:10")
		expect(formatTime(75)).toBe("1:15")
	end)
end)
