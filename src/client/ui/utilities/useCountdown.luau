--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const getSecondsLeft = require(ReplicatedStorage.Shared.utilities.getSecondsLeft)

-- Returns the whole seconds left until a server time, 0 once it has passed.
const function useCountdown(endsAt: number): number
	const secondsLeft, setSecondsLeft = React.useState(getSecondsLeft(workspace:GetServerTimeNow(), endsAt))

	React.useEffect(function()
		const thread = task.spawn(function()
			local now = workspace:GetServerTimeNow()

			while now < endsAt do
				const left = getSecondsLeft(now, endsAt)

				setSecondsLeft(left)
				-- Until the next whole second
				task.wait(endsAt - now - (left - 1))
				now = workspace:GetServerTimeNow()
			end

			setSecondsLeft(0)
		end)

		return function()
			task.cancel(thread)
		end
	end, { endsAt })

	return secondsLeft
end

return useCountdown
