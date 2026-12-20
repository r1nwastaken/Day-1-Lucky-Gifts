--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const Ripple = require(ReplicatedStorage.Packages.Ripple)

const Theme = require(script.Parent.Parent.Theme)

type Binding = typeof((React.useBinding(0)))

const BOUNCE = Theme.Bounce

-- Returns a scale that jumps above 1 and springs back each time `value` goes up.
const function useBounce(value: number): Binding
	const motion = React.useMemo(function()
		return Ripple.createMotion(1)
	end, {})
	const scale, setScale = React.useBinding(1)
	const previousValue = React.useRef(value)

	React.useEffect(function()
		const stopChange = motion:onChange(function(position)
			setScale(position)
		end)
		const stopComplete = motion:onComplete(function()
			if motion:getGoal() == BOUNCE.Scale then
				motion:spring(1, BOUNCE.Spring)
			end
		end)

		motion:start()

		return function()
			stopChange()
			stopComplete()
			motion:destroy()
		end
	end, {})

	React.useEffect(function()
		if value > (previousValue.current :: number) then
			motion:tween(BOUNCE.Scale, { duration = BOUNCE.RiseTime, easing = "quadOut" })
		end

		previousValue.current = value
	end, { value })

	return scale
end

return useBounce
