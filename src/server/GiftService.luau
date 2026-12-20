--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const CoinService = require(script.Parent.CoinService)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const GiftRules = require(ReplicatedStorage.Shared.GiftRules)
const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)
const RateLimiter = require(script.Parent.RateLimiter)
const Types = require(ReplicatedStorage.Shared.Types)
const network = require(script.Parent.network)

const random = Random.new()
const rateLimiter = RateLimiter.create(GiftConfig.RateLimit.Capacity, GiftConfig.RateLimit.RefillRate)

-- What the next gift of a player gives instead of a random rarity
const forcedRarities: { [Player]: GiftData.Rarity } = {}
-- Functions that make a gift ready to open at once
const cooldownResets: { [Types.LuckyGift]: () -> () } = {}

const function rng(): number
	return random:NextNumber()
end

const function setupGift(gift: Types.LuckyGift)
	const janitor = Janitor.new()
	const prompt = gift.prompt.ProximityPrompt
	local nextOpenAt = 0

	prompt.HoldDuration = GiftConfig.HoldDuration

	const function resetCooldown()
		janitor:Remove("Cooldown")
		nextOpenAt = 0
		gift:SetAttribute(GiftConfig.NextOpenAtAttribute, nil)
		prompt.Enabled = true
	end

	janitor:Add(
		prompt.Triggered:Connect(function(player)
			const now = workspace:GetServerTimeNow()

			-- An exploiter can fire the prompt at any moment, even when it is disabled
			if
				not rateLimiter.take(player.UserId, now)
				or not GiftRules.canOpen(now, nextOpenAt)
				or not CoinService.isReady(player)
			then
				return
			end

			const rarity, forcedRarity = GiftRules.nextRarity(GiftData.RarityList, forcedRarities[player], rng)
			const coins = GiftRules.rollCoins(rarity.coins, rng)

			forcedRarities[player] = forcedRarity :: any
			nextOpenAt = now + GiftConfig.Cooldown
			gift:SetAttribute(GiftConfig.NextOpenAtAttribute, nextOpenAt)
			prompt.Enabled = false
			CoinService.give(player, coins)
			network.GiftOpened.FireAll({
				gift = gift,
				opener = player,
				rarity = rarity.id,
				coins = coins,
			})

			janitor:Add(
				task.delay(GiftConfig.Cooldown, function()
					prompt.Enabled = true
				end),
				true,
				"Cooldown"
			)
		end),
		"Disconnect"
	)

	cooldownResets[gift] = resetCooldown
	janitor:Add(function()
		cooldownResets[gift] = nil
	end, true)

	return function()
		janitor:Destroy()
	end
end

const function setupPlayer(player: Player)
	return function()
		rateLimiter.remove(player.UserId)
		forcedRarities[player] = nil
	end
end

const function getGifts(): { Types.LuckyGift }
	const gifts: { Types.LuckyGift } = {}

	for gift in cooldownResets do
		table.insert(gifts, gift)
	end

	return gifts
end

const function resetCooldown(gift: Types.LuckyGift)
	const reset = cooldownResets[gift]

	if reset then
		reset()
	end
end

-- The next gift the player opens gives this rarity, the ones after it are random again.
const function forceNextRarity(player: Player, rarity: GiftData.Rarity)
	forcedRarities[player] = rarity
end

const function start()
	Observers.observePlayer(setupPlayer)
	Observers.observeTag(GiftConfig.Tag, setupGift, { workspace })
end

return {
	forceNextRarity = forceNextRarity,
	getGifts = getGifts,
	resetCooldown = resetCooldown,
	start = start,
}
