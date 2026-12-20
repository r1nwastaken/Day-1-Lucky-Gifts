--!strict

-- Names under which CharmSync sends state to clients. State of one player needs a key of its own.

const function coins(userId: number): string
	return `coins/{userId}`
end

return {
	coins = coins,
}
