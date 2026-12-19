--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftRules = require(ReplicatedStorage.Shared.GiftRules)
const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)
const Types = require(ReplicatedStorage.Shared.Types)
const network = require(script.Parent.network)

const function setupGift(gift: Types.LuckyGift)
	const janitor = Janitor.new()
	const prompt = gift.prompt.ProximityPrompt
	local nextOpenAt = 0

	prompt.HoldDuration = GiftConfig.HoldDuration

	janitor:Add(
		prompt.Triggered:Connect(function(player)
			const now = workspace:GetServerTimeNow()

			-- An exploiter can fire the prompt at any moment, even when it is disabled
			if not GiftRules.canOpen(now, nextOpenAt) then
				return
			end

			nextOpenAt = now + GiftConfig.Cooldown
			gift:SetAttribute(GiftConfig.NextOpenAtAttribute, nextOpenAt)
			prompt.Enabled = false
			network.GiftOpened.FireAll({
				gift = gift,
				opener = player,
				rarity = GiftConfig.Reward.rarity,
				coins = GiftConfig.Reward.coins,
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
