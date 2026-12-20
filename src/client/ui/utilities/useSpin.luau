--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const Ripple = require(ReplicatedStorage.Packages.Ripple)

type Binding = typeof((React.useBinding(0)))

const FULL_TURN = 360

-- Returns a binding with an angle in degrees that turns forever at the same speed.
const function useSpin(degreesPerSecond: number): Binding
	const binding, setBinding = React.useBinding(0)

	React.useEffect(function()
		const tween = Ripple.createTween(0, {
			duration = FULL_TURN / degreesPerSecond,
			easing = "linear",
			repeats = math.huge,
		})
		const disconnect = tween:onChange(function(value)
			setBinding(value)
		end)

		tween:start()
		tween:setGoal(FULL_TURN)

		return function()
			disconnect()
			tween:destroy()
		end
	end, { degreesPerSecond })

	return binding
end

return useSpin
