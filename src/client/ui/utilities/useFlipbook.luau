--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

type Binding = typeof((React.useBinding(0)))

-- Returns the number of the current frame, from 1 to `frameCount`. Each time `value` goes up, all frames play
-- `loops` times and stop on the last one.
const function useFlipbook(frameCount: number, framesPerSecond: number, loops: number, value: number): Binding
	const frame, setFrame = React.useBinding(frameCount)
	const previousValue = React.useRef(value)

	React.useEffect(function()
		const newLoops = if value > (previousValue.current :: number) then loops else 0
		-- A loop that was interrupted by the new value is played to its end first
		const framesLeft = frameCount - frame:getValue() + newLoops * frameCount

		previousValue.current = value

		const thread = task.spawn(function()
			for _ = 1, framesLeft do
				setFrame(frame:getValue() % frameCount + 1)
				task.wait(1 / framesPerSecond)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { value })

	return frame
end

return useFlipbook
