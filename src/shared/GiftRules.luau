--!strict

-- Pure rules of the gifts: time comes in as an argument.

const function canOpen(now: number, nextOpenAt: number): boolean
	return now >= nextOpenAt
end

return {
	canOpen = canOpen,
}
