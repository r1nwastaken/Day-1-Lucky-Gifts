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
const openLimiter = RateLimiter.create(GiftConfig.RateLimit.Capacity, GiftConfig.RateLimit.RefillRate)
const holdLimiter = RateLimiter.create(GiftConfig.RateLimit.Capacity, GiftConfig.RateLimit.RefillRate)

type Reward = {
	rarity: GiftData.Rarity,
	coins: number,
	-- The forced rarity the roll was made with, and what is left of it once the gift opens
	forced: GiftData.Rarity?,
	forcedAfter: GiftData.Rarity?,
}

-- Rolled when a player starts to hold a prompt and kept until they open a gift, whichever it is. The client knows it
-- from the start of the hold, so a new roll after letting go would let a cheater pick the best one.
const preparedRewards: { [Player]: Reward } = {}
-- The gift each player is holding now
const heldGifts: { [Player]: Types.LuckyGift } = {}

-- What the next gift of a player gives instead of a random rarity
const forcedRarities: { [Player]: GiftData.Rarity } = {}
-- Functions that make a gift ready to open at once
const cooldownResets: { [Types.LuckyGift]: () -> () } = {}

const function rng(): number
	return random:NextNumber()
end

const function rollReward(player: Player): Reward
	const forced = forcedRarities[player]
	const rarity, forcedAfter = GiftRules.nextRarity(GiftData.RarityList, forced, rng)

	return {
		rarity = rarity,
		coins = GiftRules.rollCoins(rarity.coins, rng),
		forced = forced,
		forcedAfter = forcedAfter,
	}
end

-- The reward the player has kept, or a new one. A rarity forced after the roll replaces it.
const function prepareReward(player: Player): Reward
	const kept = preparedRewards[player]
	const reward = if kept and kept.forced == forcedRarities[player] then kept else rollReward(player)

	preparedRewards[player] = reward

	return reward
end

const function takeReward(player: Player): Reward
	const reward = preparedRewards[player] or rollReward(player)

	preparedRewards[player] = nil

	-- A rarity forced during the hold is for the next gift
	if forcedRarities[player] == reward.forced then
		forcedRarities[player] = reward.forcedAfter :: any
	end

	return reward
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

	-- The clients get the reward early, so that the opening doesn't wait for the server. Nothing is paid out until
	-- the prompt fires.
	janitor:Add(
		prompt.PromptButtonHoldBegan:Connect(function(player)
			const now = workspace:GetServerTimeNow()

			if
				not holdLimiter.take(player.UserId, now)
				or not GiftRules.canOpen(now, nextOpenAt)
				or not CoinService.isReady(player)
			then
				return
			end

			const reward = prepareReward(player)

			heldGifts[player] = gift
			network.GiftPrepared.FireAll({
				gift = gift,
				openerId = player.UserId,
				rarity = reward.rarity.id,
				coins = reward.coins,
				opensAt = now + prompt.HoldDuration,
			})
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.PromptButtonHoldEnded:Connect(function(player)
			if heldGifts[player] == gift then
				heldGifts[player] = nil
				network.GiftCancelled.FireAll({ gift = gift, openerId = player.UserId })
			end
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.Triggered:Connect(function(player)
			const now = workspace:GetServerTimeNow()

			-- An exploiter can fire the prompt at any moment, even when it is disabled
			if
				not openLimiter.take(player.UserId, now)
				or not GiftRules.canOpen(now, nextOpenAt)
				or not CoinService.isReady(player)
			then
				return
			end

			const reward = takeReward(player)

			heldGifts[player] = nil
			nextOpenAt = now + GiftConfig.Cooldown
			gift:SetAttribute(GiftConfig.NextOpenAtAttribute, nextOpenAt)
			prompt.Enabled = false
			CoinService.give(player, reward.coins)
			network.GiftOpened.FireAll({
				gift = gift,
				openerId = player.UserId,
				rarity = reward.rarity.id,
				coins = reward.coins,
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

		for player, heldGift in heldGifts do
			if heldGift == gift then
				heldGifts[player] = nil
			end
		end
	end, true)

	return function()
		janitor:Destroy()
	end
end

const function setupPlayer(player: Player)
	return function()
		openLimiter.remove(player.UserId)
		holdLimiter.remove(player.UserId)
		forcedRarities[player] = nil
		preparedRewards[player] = nil
		heldGifts[player] = nil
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
