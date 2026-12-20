--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const getSecondsLeft = require(ReplicatedStorage.Shared.utilities.getSecondsLeft)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("getSecondsLeft", function()
	it("rounds up until the time has come", function()
		expect(getSecondsLeft(100, 110)).toBe(10)
		expect(getSecondsLeft(100.1, 110)).toBe(10)
		expect(getSecondsLeft(109.9, 110)).toBe(1)
	end)

	it("is 0 from that moment on", function()
		expect(getSecondsLeft(110, 110)).toBe(0)
		expect(getSecondsLeft(500, 110)).toBe(0)
	end)
end)
