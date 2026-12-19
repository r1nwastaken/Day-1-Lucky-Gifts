--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const GiftRules = require(ReplicatedStorage.Shared.GiftRules)
const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("canOpen", function()
	it("doesn't open before the cooldown ends", function()
		expect(GiftRules.canOpen(109.99, 110)).toBe(false)
	end)

	it("opens exactly when the cooldown ends and later", function()
		expect(GiftRules.canOpen(110, 110)).toBe(true)
		expect(GiftRules.canOpen(500, 110)).toBe(true)
	end)
end)
