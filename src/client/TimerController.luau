--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Observers = require(ReplicatedStorage.Packages.Observers)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const TimerStore = require(script.Parent.state.TimerStore)
const Types = require(ReplicatedStorage.Shared.Types)

const function setupGift(gift: Types.LuckyGift)
	TimerStore.add(gift)

	const stopObserving = Observers.observeAttribute(gift, GiftConfig.NextOpenAtAttribute, function(nextOpenAt)
		TimerStore.setNextOpenAt(gift, nextOpenAt :: number)

		-- The server clears the attribute when it resets a cooldown
		return function()
			TimerStore.setNextOpenAt(gift, 0)
		end
	end)

	return function()
		stopObserving()
		TimerStore.remove(gift)
	end
end

const function start()
	Observers.observeTag(GiftConfig.Tag, setupGift, { workspace })
end

return { start = start }
