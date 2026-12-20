--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Charm = require(ReplicatedStorage.Packages.Charm)

const Types = require(ReplicatedStorage.Shared.Types)

export type Timer = {
	id: number,
	-- Server time, 0 if the gift is ready
	nextOpenAt: number,
}

export type Timers = { [Types.LuckyGift]: Timer }

local lastId = 0

const timers = Charm.atom({} :: Timers)

const function setTimer(gift: Types.LuckyGift, timer: Timer?)
	const updated = table.clone(timers())
	updated[gift] = timer :: any
	timers(updated)
end

const function add(gift: Types.LuckyGift)
	lastId += 1
	setTimer(gift, { id = lastId, nextOpenAt = 0 })
end

const function setNextOpenAt(gift: Types.LuckyGift, nextOpenAt: number)
	const current = timers()[gift]

	if current then
		setTimer(gift, { id = current.id, nextOpenAt = nextOpenAt })
	end
end

const function remove(gift: Types.LuckyGift)
	setTimer(gift, nil)
end

return {
	timers = timers,
	add = add,
	setNextOpenAt = setNextOpenAt,
	remove = remove,
}
