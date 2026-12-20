--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)

const AnimationController = require(script.Parent.Parent.AnimationController)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Types = require(ReplicatedStorage.Shared.Types)
const createPartHider = require(script.Parent.Parent.utilities.createPartHider)
const createWeldedCopy = require(script.Parent.Parent.utilities.createWeldedCopy)
const fadeOutModel = require(script.Parent.Parent.utilities.fadeOutModel)
const launchCopy = require(script.Parent.Parent.utilities.launchCopy)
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

-- The real lid never leaves the gift: it hides while a copy of it flies.
const function createLidLaunch(gift: Types.LuckyGift): LidLaunch
	const parts: { BasePart } = { gift.Lid, gift.LidInside, gift.RibbonLid, gift.Bow }
	const hider = createPartHider(parts)
	const janitor = Janitor.new()
	const copies = janitor:Add(Janitor.new(), "Destroy")
	const template = janitor:Add(createWeldedCopy(gift.Lid, { gift.LidInside, gift.RibbonLid, gift.Bow }), "Destroy")

	const function reset()
		copies:Cleanup()
		hider.show()
	end

	const function play(playTween: PlayTween)
		reset()
		hider.hide()

		const riseTime = CONFIG.LaunchSpeed / CONFIG.Gravity
		const sideSpeed = randomInRange(CONFIG.LandingDistance) / (riseTime * 2)
		const direction = CFrame.Angles(0, randomInRange(NumberRange.new(0, 2 * math.pi)), 0)
		const copy = copies:Add(
			launchCopy(
				template,
				CONFIG.Gravity,
				direction.LookVector * sideSpeed + Vector3.yAxis * CONFIG.LaunchSpeed,
				direction.RightVector * -math.rad(CONFIG.SpinSpeed)
			),
			"Destroy"
		)

		-- Solid only on the way down, so that nothing above the gift stops the launch
		task.wait(riseTime)

		for _, part in copy:GetChildren() do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end

		task.wait(riseTime + CONFIG.RestTime)

		fadeOutModel(playTween, copy, CONFIG.FadeOutTime)
		task.wait(CONFIG.FadeOutTime)
		copies:Cleanup()
		hider.fadeIn(playTween, CONFIG.FadeInTime)
		task.wait(CONFIG.FadeInTime)
		reset()
	end

	return {
		play = play,
		reset = reset,
		destroy = function()
			reset()
			janitor:Destroy()
		end,
	}
end

return createLidLaunch
