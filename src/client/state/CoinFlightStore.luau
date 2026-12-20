--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Charm = require(ReplicatedStorage.Packages.Charm)

export type Flight = {
	-- Where the coins start, relative to the screen
	from: Vector2,
	-- Whether the first coin has reached the counter
	hasLanded: boolean,
}

export type Flights = { [number]: Flight }

local lastId = 0

const flights = Charm.atom({} :: Flights)

const function setFlight(id: number, flight: Flight?)
	const updated = table.clone(flights())
	updated[id] = flight :: any
	flights(updated)
end

const function launch(from: Vector2)
	lastId += 1
	setFlight(lastId, { from = from, hasLanded = false })
end

const function land(id: number)
	const current = flights()[id]

	if current then
		setFlight(id, { from = current.from, hasLanded = true })
	end
end

const function remove(id: number)
	setFlight(id, nil)
end

-- Whether there are coins on the way that the counter shouldn't show yet.
const function isWaiting(): boolean
	for _, flight in flights() do
		if not flight.hasLanded then
			return true
		end
	end

	return false
end

return {
	flights = flights,
	launch = launch,
	land = land,
	remove = remove,
	isWaiting = isWaiting,
}
