--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const Ripple = require(ReplicatedStorage.Packages.Ripple)

export type SpringOptions = typeof(Ripple.config.default)

type Binding = typeof((React.useBinding(0)))
type Spring = typeof(Ripple.createSpring(0))

-- Returns a binding that springs from `initialValue` to `goal`, and the spring itself.
const function useSpring(initialValue: number, goal: number, options: SpringOptions): (Binding, Spring)
	const spring = React.useMemo(function()
		return Ripple.createSpring(initialValue, options)
	end, {})
	const binding, setBinding = React.useBinding(initialValue)

	React.useEffect(function()
		const disconnect = spring:onChange(function(value)
			setBinding(value)
		end)

		spring:start()

		return function()
			disconnect()
			spring:destroy()
		end
	end, {})

	React.useEffect(function()
		spring:setGoal(goal, options)
	end, { goal, options } :: { any })

	return binding, spring
end

return useSpring
