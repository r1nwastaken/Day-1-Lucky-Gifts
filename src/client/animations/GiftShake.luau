--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

const AnimationController = require(script.Parent.Parent.AnimationController)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const createPoseRig = require(script.Parent.Parent.utilities.createPoseRig)

type PlayTween = AnimationController.PlayTween
type PoseRig = createPoseRig.PoseRig

const CONFIG = GiftConfig.ShakeAnimation

-- Taller gets thinner and flatter gets wider, so that the volume stays the same
const function getStretch(amount: number): Vector3
	const height = 1 + amount
	const width = 1 / math.sqrt(height)

	return Vector3.new(width, height, width)
end

-- One hop: up with a tilt to the side (1 or -1), down flat on the floor, squash.
const function hop(playTween: PlayTween, rig: PoseRig, width: number, side: number, strength: number, time: number)
	const riseTime = time * CONFIG.RisePart
	const fallTime = time * CONFIG.FallPart
	const squashTime = time - riseTime - fallTime

	const tilt = math.rad(CONFIG.TiltAngle) * strength
	const twist = math.rad(CONFIG.TwistAngle) * strength
	-- The lower corner of a tilted box would go through the floor
	const lift = math.sin(tilt) * width / 2

	const rise = TweenInfo.new(riseTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	playTween(rig.offset, rise, {
		Value = CFrame.new(0, CONFIG.HopHeight * strength + lift, 0) * CFrame.Angles(0, twist * side, tilt * side),
	})
	playTween(rig.stretch, rise, { Value = getStretch(CONFIG.Stretch * strength) })
	task.wait(riseTime)

	playTween(rig.offset, TweenInfo.new(fallTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Value = CFrame.identity,
	})
	task.wait(fallTime)

	playTween(rig.stretch, TweenInfo.new(squashTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Value = getStretch(-CONFIG.Squash * strength),
	})
	task.wait(squashTime)
end

-- Hops from side to side for `duration`, stronger and faster towards the end.
const function shake(playTween: PlayTween, rig: PoseRig, width: number, duration: number)
	const startedAt = os.clock()
	local side = 1
	local elapsed = 0

	while elapsed < duration do
		const progress = TweenService:GetValue(elapsed / duration, CONFIG.BuildUpStyle, Enum.EasingDirection.In)
		const strength = math.lerp(CONFIG.StartStrength, 1, progress)
		const hopTime = math.lerp(CONFIG.StartHopTime, CONFIG.EndHopTime, progress)

		hop(playTween, rig, width, side, strength, hopTime)
		side = -side
		elapsed = os.clock() - startedAt
	end
end

-- Drops to the floor with a bounce and wobbles back to the normal shape.
const function settle(playTween: PlayTween, rig: PoseRig)
	const time = CONFIG.SettleTime

	playTween(rig.offset, TweenInfo.new(time, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
		Value = CFrame.identity,
	})
	playTween(rig.stretch, TweenInfo.new(time, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
		Value = Vector3.one,
	})
	task.wait(time)
end

return {
	shake = shake,
	settle = settle,
}
