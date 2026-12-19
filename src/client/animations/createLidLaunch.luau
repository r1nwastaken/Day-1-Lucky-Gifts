--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const AnimationController = require(script.Parent.Parent.AnimationController)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Types = require(ReplicatedStorage.Shared.Types)
const createWeldedCopy = require(script.Parent.Parent.utilities.createWeldedCopy)
const randomInRange = require(script.Parent.Parent.utilities.randomInRange)

type PlayTween = AnimationController.PlayTween

export type LidLaunch = {
	-- Animation: the lid shoots up, falls down next to the gift, fades out and appears on the gift again
	play: (playTween: PlayTween) -> (),
	-- Puts the lid back on the gift at once
	reset: () -> (),
	destroy: () -> (),
}

const CONFIG = GiftConfig.LidAnimation

-- Makes the part fall with its own gravity instead of the one of the workspace.
const function setGravity(part: BasePart, gravity: number)
	const attachment = Instance.new("Attachment")
	const force = Instance.new("VectorForce")

	attachment.Parent = part
	force.ApplyAtCenterOfMass = true
	force.Attachment0 = attachment
	force.Force = Vector3.yAxis * part.Mass * (workspace.Gravity - gravity)
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.Parent = part
end

-- The real lid never leaves the gift: it hides while a copy of it flies.
const function createLidLaunch(gift: Types.LuckyGift): LidLaunch
	const parts: { BasePart } = { gift.Lid, gift.LidInside, gift.RibbonLid, gift.Bow }
	const copyTemplate = createWeldedCopy(gift.Lid, { gift.LidInside, gift.RibbonLid, gift.Bow })
	const restStates: { [BasePart]: { transparency: number, canCollide: boolean } } = {}
	local flyingLid: Model? = nil

	for _, part in parts do
		restStates[part] = { transparency = part.Transparency, canCollide = part.CanCollide }
	end

	const function removeFlyingLid()
		if flyingLid then
			flyingLid:Destroy()
			flyingLid = nil
		end
	end

	const function reset()
		removeFlyingLid()

		for part, state in restStates do
			part.Transparency = state.transparency
			part.CanCollide = state.canCollide
		end
	end

	const function play(playTween: PlayTween)
		reset()

		for _, part in parts do
			part.Transparency = 1
			part.CanCollide = false
		end

		const copy = copyTemplate:Clone()
		const root = copy.PrimaryPart :: BasePart
		const riseTime = CONFIG.LaunchSpeed / CONFIG.Gravity
		const sideSpeed = randomInRange(CONFIG.LandingDistance) / (riseTime * 2)
		const direction = CFrame.Angles(0, randomInRange(NumberRange.new(0, 2 * math.pi)), 0)

		flyingLid = copy
		setGravity(root, CONFIG.Gravity)
		copy.Parent = workspace
		root.AssemblyLinearVelocity = direction.LookVector * sideSpeed + Vector3.yAxis * CONFIG.LaunchSpeed
		root.AssemblyAngularVelocity = direction.RightVector * -math.rad(CONFIG.SpinSpeed)

		-- Solid only on the way down, so that nothing above the gift stops the launch
		task.wait(riseTime)

		for _, part in copy:GetChildren() do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end

		task.wait(riseTime + CONFIG.RestTime)

		for _, part in copy:GetChildren() do
			playTween(part, TweenInfo.new(CONFIG.FadeOutTime), { Transparency = 1 })
		end

		task.wait(CONFIG.FadeOutTime)
		removeFlyingLid()

		for part, state in restStates do
			playTween(part, TweenInfo.new(CONFIG.FadeInTime), { Transparency = state.transparency })
		end

		task.wait(CONFIG.FadeInTime)
		reset()
	end

	return {
		play = play,
		reset = reset,
		destroy = function()
			reset()
			copyTemplate:Destroy()
		end,
	}
end

return createLidLaunch
