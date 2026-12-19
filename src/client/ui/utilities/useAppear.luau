--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const Theme = require(script.Parent.Parent.Theme)
const useSpring = require(script.Parent.useSpring)

type Binding = typeof((React.useBinding(0)))

-- Returns a scale that springs in while shown and shrinks away after; `onHidden` runs once it is gone.
const function useAppear(isShown: boolean, enterSpring: useSpring.SpringOptions, onHidden: () -> ()): Binding
	const scale, spring = useSpring(0, if isShown then 1 else 0, if isShown then enterSpring else Theme.Springs.Exit)

	React.useEffect(function()
		local cleanup = function() end

		if not isShown then
			if spring:idle() then
				onHidden()
			else
				cleanup = spring:onComplete(function()
					onHidden()
				end)
			end
		end

		return cleanup
	end, { isShown, onHidden } :: { any })

	return scale
end

return useAppear
