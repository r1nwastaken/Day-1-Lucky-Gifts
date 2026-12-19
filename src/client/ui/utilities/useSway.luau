--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const Ripple = require(ReplicatedStorage.Packages.Ripple)

type Binding = typeof((React.useBinding(0)))

-- Returns a binding that goes between -1 and 1 forever, `time` seconds each way.
const function useSway(time: number): Binding
	const binding, setBinding = React.useBinding(-1)

	React.useEffect(function()
		const tween = Ripple.createTween(-1, {
			duration = time,
			easing = "sineInOut",
			repeats = math.huge,
			reverses = true,
		})
		const disconnect = tween:onChange(function(value)
			setBinding(value)
		end)

		tween:start()
		tween:setGoal(1)

		return function()
			disconnect()
			tween:destroy()
		end
	end, { time })

	return binding
end

return useSway
