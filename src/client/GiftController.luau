--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const AnimationController = require(script.Parent.AnimationController)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftIdle = require(script.Parent.animations.GiftIdle)
const GiftShake = require(script.Parent.animations.GiftShake)
const OpeningController = require(script.Parent.OpeningController)
const PromptStore = require(script.Parent.state.PromptStore)
const Types = require(ReplicatedStorage.Shared.Types)
const createLidLaunch = require(script.Parent.animations.createLidLaunch)
const createPoseRig = require(script.Parent.utilities.createPoseRig)
const createRibbonSnap = require(script.Parent.animations.createRibbonSnap)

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
	-- Each animation that runs at the same time needs a target of its own
	const lid = gift.Lid
	const ribbon = gift.RibbonFront
	const janitor = Janitor.new()
	const rig = createPoseRig(getVisibleParts(gift), gift:GetPivot())
	const lidLaunch = createLidLaunch(gift)
	const ribbonSnap = createRibbonSnap(gift)
	const width = gift:GetExtentsSize().X
	local isShaking = false

	janitor:Add(rig.destroy, true)
	janitor:Add(function()
		AnimationController.stop(gift)
		AnimationController.stop(lid)
		AnimationController.stop(ribbon)
		lidLaunch.destroy()
		ribbonSnap.destroy()
	end, true)

	const function bob(playTween: AnimationController.PlayTween)
		GiftIdle.bob(playTween, rig)
	end

	const function settleAndBob(playTween: AnimationController.PlayTween)
		GiftShake.settle(playTween, rig)
		bob(playTween)
	end

	AnimationController.play(gift, bob)

	janitor:Add(
		prompt.PromptButtonHoldBegan:Connect(function()
			isShaking = true

			-- The gift can't shake without its lid and ribbons
			AnimationController.stop(lid)
			AnimationController.stop(ribbon)
			lidLaunch.reset()
			ribbonSnap.reset()

			AnimationController.play(gift, function(playTween)
				GiftShake.shake(playTween, rig, width, prompt.HoldDuration)
				isShaking = false
				settleAndBob(playTween)
			end)
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.PromptButtonHoldEnded:Connect(function()
			-- After a full hold the gift is already settling by itself
			if isShaking then
				isShaking = false
				AnimationController.play(gift, settleAndBob)
			end
		end),
		"Disconnect"
	)

	janitor:Add(
		OpeningController.onOpened(function(opening)
			if opening.gift ~= gift then
				return
			end

			isShaking = false

			-- The server disables the prompt a moment later. The others wait for that, because their opening can turn
			-- out to be cancelled, and then the prompt has to stay.
			if opening.openerId == Players.LocalPlayer.UserId then
				PromptStore.hide(prompt)
			end

			AnimationController.play(gift, function(playTween)
				GiftShake.settle(playTween, rig)
			end)
			AnimationController.play(ribbon, ribbonSnap.play)
			AnimationController.play(lid, function(playTween)
				lidLaunch.play(playTween)
				-- The gift stays still until it is whole again
				AnimationController.play(gift, bob)
			end)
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
