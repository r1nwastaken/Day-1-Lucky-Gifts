--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const SoundController = require(script.Parent.SoundController)
const SoundData = require(ReplicatedStorage.Shared.SoundData)
const Types = require(ReplicatedStorage.Shared.Types)
const network = require(script.Parent.network)

const function setupGift(gift: Types.LuckyGift)
	const prompt = gift.prompt.ProximityPrompt
	const options: SoundController.Options = { parent = gift.prompt :: Instance }
	const janitor = Janitor.new()

	janitor:Add(
		prompt.PromptButtonHoldBegan:Connect(function()
			janitor:Add(SoundController.playRandom(SoundData.GiftHold, options), "Destroy", "Hold")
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
		network.GiftOpened.On(function(opening)
			if opening.gift == gift then
				SoundController.play(SoundData.GiftOpen, options)
				SoundController.playRandom(SoundData.LidOpen, options)
				SoundController.play(SoundData.RewardAppear, options)
				SoundController.playRandom(SoundData.Fireworks, options)
			end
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
