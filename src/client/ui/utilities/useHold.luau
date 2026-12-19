--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const Ripple = require(ReplicatedStorage.Packages.Ripple)

const useSpring = require(script.Parent.useSpring)

type Binding = typeof((React.useBinding(0)))

-- Returns a binding that builds up from 0 to 1 over `duration` while held, and springs back to 0 when let go.
const function useHold(
	isHeld: boolean,
	duration: number,
	easing: string,
	releaseSpring: useSpring.SpringOptions
): Binding
	const motion = React.useMemo(function()
		return Ripple.createMotion(0)
	end, {})
	const binding, setBinding = React.useBinding(0)

	React.useEffect(function()
		const disconnect = motion:onChange(function(value)
			setBinding(value)
		end)

		motion:start()

		return function()
			disconnect()
			motion:destroy()
		end
	end, {})

	React.useEffect(function()
		if isHeld then
			motion:tween(1, { duration = duration, easing = easing :: any })
		else
			motion:spring(0, releaseSpring)
		end
	end, { isHeld, duration, easing, releaseSpring } :: { any })

	return binding
end

return useHold
