--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Observers = require(ReplicatedStorage.Packages.Observers)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Types = require(ReplicatedStorage.Shared.Types)

const ATTRIBUTE = GiftConfig.NextOpenAtAttribute

-- Calls `onStart` when the gift begins to cool down and `onReady` when it can be opened again.
-- Returns a function that stops observing, it calls neither of them.
const function observeCooldown(gift: Types.LuckyGift, onStart: () -> (), onReady: () -> ()): () -> ()
	return Observers.observeAttribute(gift, ATTRIBUTE, function(nextOpenAt)
		const secondsLeft = (nextOpenAt :: number) - workspace:GetServerTimeNow()

		-- The attribute stays after the cooldown, so it can be an old one
		if secondsLeft <= 0 then
			return nil
		end

		onStart()

		local isReady = false
		const thread = task.delay(secondsLeft, function()
			isReady = true
			onReady()
		end)

		return function()
			if isReady then
				return
			end

			task.cancel(thread)

			-- The server clears the attribute when it resets a cooldown
			if gift:GetAttribute(ATTRIBUTE) == nil then
				onReady()
			end
		end
	end)
end

return observeCooldown
