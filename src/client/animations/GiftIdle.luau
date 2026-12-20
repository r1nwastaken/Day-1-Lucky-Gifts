--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const AnimationController = require(script.Parent.Parent.AnimationController)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const createPoseRig = require(script.Parent.Parent.utilities.createPoseRig)

const CONFIG = GiftConfig.IdleAnimation
const BOB = TweenInfo.new(CONFIG.Period / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

-- Floats up and down from the rest pose. Never returns: stop it, or play another animation on the gift.
const function bob(playTween: AnimationController.PlayTween, rig: createPoseRig.PoseRig)
	playTween(rig.offset, BOB, { Value = CFrame.new(0, CONFIG.BobHeight, 0) })
	coroutine.yield()
end

return { bob = bob }
