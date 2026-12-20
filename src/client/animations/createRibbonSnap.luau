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

export type RibbonSnap = {
	-- Animation: the side ribbons fly apart, fade out and come back together with the lid
	play: (playTween: PlayTween) -> (),
	-- Puts the ribbons back on the gift at once
	reset: () -> (),
	destroy: () -> (),
}

const CONFIG = GiftConfig.RibbonAnimation
const LID = GiftConfig.LidAnimation
-- Seconds from the opening until the lid starts to come back
const RETURN_TIME = 2 * LID.LaunchSpeed / LID.Gravity + LID.RestTime + LID.FadeOutTime

const random = Random.new()

-- The real ribbons never leave the gift: they hide while copies of them fly.
const function createRibbonSnap(gift: Types.LuckyGift): RibbonSnap
	const ribbons: { BasePart } = { gift.RibbonBack, gift.RibbonFront, gift.RibbonLeft, gift.RibbonRight }
	const hider = createPartHider(ribbons)
	const janitor = Janitor.new()
	const copies = janitor:Add(Janitor.new(), "Destroy")
	const templates: { [BasePart]: Model } = {}

	for _, ribbon in ribbons do
		templates[ribbon] = janitor:Add(createWeldedCopy(ribbon, {}), "Destroy")
	end

	const function reset()
		copies:Cleanup()
		hider.show()
	end

	const function launch(ribbon: BasePart): Model
		const offset = ribbon.Position - gift.Box.Position
		const outward = Vector3.new(offset.X, 0, offset.Z).Unit

		return launchCopy(
			templates[ribbon],
			CONFIG.Gravity,
			outward * randomInRange(CONFIG.SideSpeed) + Vector3.yAxis * randomInRange(CONFIG.UpSpeed),
			random:NextUnitVector() * math.rad(CONFIG.SpinSpeed)
		)
	end

	const function play(playTween: PlayTween)
		reset()
		hider.hide()

		const flying: { Model } = {}

		for _, ribbon in ribbons do
			table.insert(flying, copies:Add(launch(ribbon), "Destroy"))
		end

		task.wait(CONFIG.FlyTime)

		for _, copy in flying do
			fadeOutModel(playTween, copy, CONFIG.FadeOutTime)
		end

		task.wait(CONFIG.FadeOutTime)
		copies:Cleanup()
		task.wait(RETURN_TIME - CONFIG.FlyTime - CONFIG.FadeOutTime)
		hider.fadeIn(playTween, LID.FadeInTime)
		task.wait(LID.FadeInTime)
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

return createRibbonSnap
