--!strict

const AnimationController = require(script.Parent.Parent.AnimationController)

export type PartHider = {
	hide: () -> (),
	show: () -> (),
	-- Starts to fade the parts in; call `show` when it is over
	fadeIn: (playTween: AnimationController.PlayTween, time: number) -> (),
}

-- Hides parts and brings them back the way they were when this was called.
const function createPartHider(parts: { BasePart }): PartHider
	const restStates: { [BasePart]: { transparency: number, canCollide: boolean } } = {}

	for _, part in parts do
		restStates[part] = { transparency = part.Transparency, canCollide = part.CanCollide }
	end

	return {
		hide = function()
			for part in restStates do
				part.Transparency = 1
				part.CanCollide = false
			end
		end,
		show = function()
			for part, state in restStates do
				part.Transparency = state.transparency
				part.CanCollide = state.canCollide
			end
		end,
		fadeIn = function(playTween: AnimationController.PlayTween, time: number)
			for part, state in restStates do
				playTween(part, TweenInfo.new(time), { Transparency = state.transparency })
			end
		end,
	}
end

return createPartHider
