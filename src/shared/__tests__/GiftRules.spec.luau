--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const GiftData = require(ReplicatedStorage.Shared.GiftData)
const GiftRules = require(ReplicatedStorage.Shared.GiftRules)
const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RARITIES = GiftData.RarityList
const SEED = 31
const ALMOST_ONE = 1 - 2 ^ -53

const function seeded(seed: number): GiftRules.Rng
	const random = Random.new(seed)

	return function()
		return random:NextNumber()
	end
end

const function always(value: number): GiftRules.Rng
	return function()
		return value
	end
end

const function countRolls(rolls: number, rng: GiftRules.Rng): { [string]: number }
	const counts: { [string]: number } = {}

	for _ = 1, rolls do
		const id = GiftRules.rollRarity(RARITIES, rng).id
		counts[id] = (counts[id] or 0) + 1
	end

	return counts
end

describe("canOpen", function()
	it("doesn't open before the cooldown ends", function()
		expect(GiftRules.canOpen(109.99, 110)).toBe(false)
	end)

	it("opens exactly when the cooldown ends and later", function()
		expect(GiftRules.canOpen(110, 110)).toBe(true)
		expect(GiftRules.canOpen(500, 110)).toBe(true)
	end)
end)

describe("rollRarity", function()
	it("gives only known rarities", function()
		for id in countRolls(10_000, seeded(SEED)) do
			expect(GiftData.Rarities[id] ~= nil).toBe(true)
		end
	end)

	it("gives the same sequence for the same seed", function()
		const first = seeded(SEED)
		const second = seeded(SEED)

		for _ = 1, 1_000 do
			expect(GiftRules.rollRarity(RARITIES, first).id).toBe(GiftRules.rollRarity(RARITIES, second).id)
		end
	end)

	it("lands in the first and the last rarity at the ends of the range", function()
		expect(GiftRules.rollRarity(RARITIES, always(0)).id).toBe("common")
		expect(GiftRules.rollRarity(RARITIES, always(ALMOST_ONE)).id).toBe("legendary")
	end)

	it("starts the next rarity exactly on the boundary", function()
		expect(GiftRules.rollRarity(RARITIES, always(0.5999)).id).toBe("common")
		expect(GiftRules.rollRarity(RARITIES, always(0.6)).id).toBe("rare")
		expect(GiftRules.rollRarity(RARITIES, always(0.8799)).id).toBe("rare")
		expect(GiftRules.rollRarity(RARITIES, always(0.88)).id).toBe("epic")
		expect(GiftRules.rollRarity(RARITIES, always(0.9799)).id).toBe("epic")
		expect(GiftRules.rollRarity(RARITIES, always(0.98)).id).toBe("legendary")
	end)

	it("follows the weights (chi-squared, 3 degrees of freedom, alpha 0.001)", function()
		const rolls = 100_000
		const counts = countRolls(rolls, seeded(SEED))
		local chiSquared = 0

		for _, rarity in RARITIES do
			const expected = rolls * rarity.weight / 100
			chiSquared += ((counts[rarity.id] or 0) - expected) ^ 2 / expected
		end

		expect(chiSquared).toBeLessThan(16.27)
	end)
end)

describe("nextRarity", function()
	it("gives the forced rarity once, then the weights decide again", function()
		const legendary = GiftData.Rarities.legendary
		-- Without a forced rarity this is always common
		const rng = always(0)

		const first, forcedAfterFirst = GiftRules.nextRarity(RARITIES, legendary, rng)
		const second, forcedAfterSecond = GiftRules.nextRarity(RARITIES, forcedAfterFirst, rng)

		expect(first.id).toBe("legendary")
		expect(second.id).toBe("common")
		expect(forcedAfterSecond).toBe(nil)
	end)
end)

describe("rollCoins", function()
	it("gives both ends of the range", function()
		for _, rarity in RARITIES do
			expect(GiftRules.rollCoins(rarity.coins, always(0))).toBe(rarity.coins.Min)
			expect(GiftRules.rollCoins(rarity.coins, always(ALMOST_ONE))).toBe(rarity.coins.Max)
		end
	end)

	it("gives whole coins within the range", function()
		const rng = seeded(SEED)

		for _, rarity in RARITIES do
			for _ = 1, 1_000 do
				const coins = GiftRules.rollCoins(rarity.coins, rng)

				expect(coins % 1).toBe(0)
				expect(coins >= rarity.coins.Min and coins <= rarity.coins.Max).toBe(true)
			end
		end
	end)
end)
