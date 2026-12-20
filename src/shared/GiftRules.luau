--!strict

-- Pure rules of the gifts: time and random numbers come in as arguments.

const GiftData = require(script.Parent.GiftData)

-- Returns a random number from 0 up to, but not including, 1
export type Rng = () -> number

const function canOpen(now: number, nextOpenAt: number): boolean
	return now >= nextOpenAt
end

-- One roll over the weights laid end to end: the rarity it lands on wins.
const function rollRarity(rarities: { GiftData.Rarity }, rng: Rng): GiftData.Rarity
	local totalWeight = 0

	for _, rarity in rarities do
		totalWeight += rarity.weight
	end

	const roll = rng() * totalWeight
	local cumulativeWeight = 0

	for _, rarity in rarities do
		cumulativeWeight += rarity.weight

		if roll < cumulativeWeight then
			return rarity
		end
	end

	return rarities[#rarities]
end

-- The rarity of the next gift, and what is forced after it: a forced rarity works once, then the weights decide again.
const function nextRarity(
	rarities: { GiftData.Rarity },
	forced: GiftData.Rarity?,
	rng: Rng
): (GiftData.Rarity, GiftData.Rarity?)
	return forced or rollRarity(rarities, rng), nil
end

const function rollCoins(coins: NumberRange, rng: Rng): number
	return coins.Min + math.floor(rng() * (coins.Max - coins.Min + 1))
end

return {
	canOpen = canOpen,
	nextRarity = nextRarity,
	rollCoins = rollCoins,
	rollRarity = rollRarity,
}
