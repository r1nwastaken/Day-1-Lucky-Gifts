--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const GiftData = require(ReplicatedStorage.Shared.GiftData)
const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("RarityList", function()
	it("has weights that add up to 100", function()
		local total = 0

		for _, rarity in GiftData.RarityList do
			total += rarity.weight
		end

		expect(total).toBe(100)
	end)

	it("has a name, a color and a jingle for every rarity", function()
		for _, rarity in GiftData.RarityList do
			expect(#rarity.name > 0).toBe(true)
			expect(typeof(rarity.color)).toBe("Color3")
			expect(#rarity.jingle.id > 0).toBe(true)
		end
	end)
end)
