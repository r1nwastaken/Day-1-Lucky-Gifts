--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const CoinService = require(script.Parent.CoinService)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const GiftRules = require(ReplicatedStorage.Shared.GiftRules)
const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)
const Types = require(ReplicatedStorage.Shared.Types)
const network = require(script.Parent.network)

const random = Random.new()

const function rng(): number
	return random:NextNumber()
end

const function setupGift(gift: Types.LuckyGift)
	const janitor = Janitor.new()
	const prompt = gift.prompt.ProximityPrompt
	local nextOpenAt = 0

	prompt.HoldDuration = GiftConfig.HoldDuration

	janitor:Add(
		prompt.Triggered:Connect(function(player)
			const now = workspace:GetServerTimeNow()

			-- An exploiter can fire the prompt at any moment, even when it is disabled
			if not GiftRules.canOpen(now, nextOpenAt) or not CoinService.isReady(player) then
				return
			end

			const rarity = GiftRules.rollRarity(GiftData.RarityList, rng)
			const coins = GiftRules.rollCoins(rarity.coins, rng)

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

	return function()
		janitor:Destroy()
	end
end

const function start()
	Observers.observeTag(GiftConfig.Tag, setupGift, { workspace })
end

return { start = start }
