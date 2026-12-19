--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const AnimationController = require(script.Parent.AnimationController)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftShake = require(script.Parent.animations.GiftShake)
const Types = require(ReplicatedStorage.Shared.Types)
const createLidLaunch = require(script.Parent.animations.createLidLaunch)
const createPoseRig = require(script.Parent.utilities.createPoseRig)
const network = require(script.Parent.network)

-- The part that holds the prompt stays still, otherwise the prompt UI would jump together with the gift.
const function getVisibleParts(gift: Types.LuckyGift): { BasePart }
	const parts: { BasePart } = {}

	for _, descendant in gift:GetDescendants() do
		if descendant:IsA("BasePart") and descendant ~= gift.prompt then
			table.insert(parts, descendant)
		end
	end

	return parts
end

const function setupGift(gift: Types.LuckyGift)
	const prompt = gift.prompt.ProximityPrompt
	const lid = gift.Lid
	const janitor = Janitor.new()
	const rig = createPoseRig(getVisibleParts(gift), gift:GetPivot())
	const lidLaunch = createLidLaunch(gift)
	const width = gift:GetExtentsSize().X
	local isShaking = false

	janitor:Add(rig.destroy, true)
	janitor:Add(function()
		AnimationController.stop(gift)
		AnimationController.stop(lid)
		lidLaunch.destroy()
	end, true)

	const function settle()
		isShaking = false

		AnimationController.play(gift, function(playTween)
			GiftShake.settle(playTween, rig)
		end)
	end

	janitor:Add(
		prompt.PromptButtonHoldBegan:Connect(function()
			isShaking = true

			-- The gift can't shake without its lid
			AnimationController.stop(lid)
			lidLaunch.reset()

			AnimationController.play(gift, function(playTween)
				GiftShake.shake(playTween, rig, width, prompt.HoldDuration)
				isShaking = false
				GiftShake.settle(playTween, rig)
			end)
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.PromptButtonHoldEnded:Connect(function()
			-- After a full hold the gift is already settling by itself
			if isShaking then
				settle()
			end
		end),
		"Disconnect"
	)

	janitor:Add(
		network.GiftOpened.On(function(opening)
			if opening.gift == gift then
				settle()
				AnimationController.play(lid, lidLaunch.play)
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
