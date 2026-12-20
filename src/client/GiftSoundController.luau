--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const OpeningController = require(script.Parent.OpeningController)
const SoundController = require(script.Parent.SoundController)
const SoundData = require(ReplicatedStorage.Shared.SoundData)
const Types = require(ReplicatedStorage.Shared.Types)
const observeCooldown = require(script.Parent.observeCooldown)

const function setupGift(gift: Types.LuckyGift)
	const prompt = gift.prompt.ProximityPrompt
	const options: SoundController.Options = { parent = gift.prompt :: Instance }
	const janitor = Janitor.new()

	janitor:Add(
		prompt.PromptButtonHoldBegan:Connect(function()
			const hold = SoundController.playRandom(SoundData.GiftHold, options)

			if hold then
				janitor:Add(hold, "Destroy", "Hold")
			end

			janitor:Add(SoundController.play(SoundData.GiftShake, options), "Destroy", "Shake")
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.PromptButtonHoldEnded:Connect(function()
			-- Deferred, because after a full hold Triggered may fire after this event
			task.defer(function()
				janitor:RemoveList("Hold", "Shake")
			end)
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.Triggered:Connect(function()
			-- After a full hold the sounds play to their end
			janitor:RemoveListNoClean("Hold", "Shake")
		end),
		"Disconnect"
	)

	janitor:Add(
		OpeningController.onOpened(function(opening)
			if opening.gift == gift then
				SoundController.play(SoundData.GiftOpen, options)
				SoundController.playRandom(SoundData.LidOpen, options)
				SoundController.playRandom(SoundData.RibbonTear, options)
				SoundController.playRandom(SoundData.CoinBurst, options)
				SoundController.playRandom(SoundData.LabelAppear, options)
				SoundController.play(GiftData.Rarities[opening.rarity].jingle, options)
				SoundController.playRandom(SoundData.Fireworks, options)
			end
		end),
		true
	)

	janitor:Add(
		observeCooldown(gift, function() end, function()
			SoundController.playRandom(SoundData.GiftReady, options)
		end),
		true
	)

	return function()
		janitor:Destroy()
	end
end

const function start()
	Observers.observeTag(GiftConfig.Tag, setupGift, { workspace })
end

return { start = start }
