--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

const Janitor = require(ReplicatedStorage.Packages.Janitor)

-- Starts a tween that is cancelled together with the animation. It doesn't wait for the tween to end.
export type PlayTween = (instance: Instance, tweenInfo: TweenInfo, goals: { [string]: any }) -> ()

-- Steps of the animation, with `task.wait` between them. It has to return only when its last tween is over;
-- one that repeats forever never returns.
export type Animation = (playTween: PlayTween) -> ()

const janitors: { [Instance]: typeof(Janitor.new()) } = {}

-- Cuts the animation of `target` short and leaves it in the pose it has at this moment.
const function stop(target: Instance)
	const janitor = janitors[target]

	if janitor then
		janitors[target] = nil
		janitor:Destroy()
	end
end

-- A target has one animation at a time, so that two of them never fight over the same properties.
const function play(target: Instance, animation: Animation)
	stop(target)

	const janitor = Janitor.new()
	janitors[target] = janitor

	const function playTween(instance: Instance, tweenInfo: TweenInfo, goals: { [string]: any })
		const tween = TweenService:Create(instance, tweenInfo, goals)

		janitor:Add(tween, "Cancel")
		tween:Play()
	end

	janitor:Add(
		task.defer(function()
			animation(playTween)
			janitors[target] = nil
		end),
		true
	)
end

return {
	play = play,
	stop = stop,
}
