--!strict

-- Whole seconds until `endsAt`, rounded up, so that 0 means the time has come.
const function getSecondsLeft(now: number, endsAt: number): number
	return math.max(0, math.ceil(endsAt - now))
end

return getSecondsLeft
