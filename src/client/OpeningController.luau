--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftRules = require(ReplicatedStorage.Shared.GiftRules)
const Types = require(ReplicatedStorage.Shared.Types)
const createSignal = require(script.Parent.utilities.createSignal)
const network = require(script.Parent.network)

export type Opening = {
	gift: Model,
	openerId: number,
	rarity: string,
	coins: number,
}

-- Seconds the server has to confirm an opening; after that the next GiftOpened counts as a new one
const CONFIRM_TIMEOUT = 2

-- Fires once for every opening. The clients know the reward from the start of the hold, so it doesn't wait for the
-- server: it fires when the local player finishes the hold, or when the hold of another player should be over.
const opened = createSignal() :: createSignal.Signal<Opening>

const function setupGift(gift: Types.LuckyGift)
	const prompt = gift.prompt.ProximityPrompt
	const janitor = Janitor.new()
	-- Holds of the other players: threads that wait for the end, by user id
	const otherHolds = janitor:Add(Janitor.new(), "Destroy")
	local isHolding = false
	-- What the local player gets for this hold, nil until it arrives
	local prepared: Opening? = nil
	-- The player whose opening is shown, but not confirmed by the server yet
	local shownOpenerId: number? = nil
	local confirmUntil = 0

	const function forget()
		isHolding = false
		prepared = nil
	end

	const function isUnconfirmed(): boolean
		return shownOpenerId ~= nil and os.clock() < confirmUntil
	end

	const function showEarly(opening: Opening)
		const nextOpenAt = (gift:GetAttribute(GiftConfig.NextOpenAtAttribute) or 0) :: number

		-- Two players can hold the same gift, the first one opens it
		if isUnconfirmed() or not GiftRules.canOpen(workspace:GetServerTimeNow(), nextOpenAt) then
			return
		end

		shownOpenerId = opening.openerId
		confirmUntil = os.clock() + CONFIRM_TIMEOUT
		opened.fire(opening)
	end

	janitor:Add(
		prompt.PromptButtonHoldBegan:Connect(function()
			isHolding = true
			prepared = nil
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.PromptButtonHoldEnded:Connect(function()
			-- Deferred, because after a full hold Triggered may fire after this event
			task.defer(forget)
		end),
		"Disconnect"
	)

	janitor:Add(
		prompt.Triggered:Connect(function()
			const opening = prepared

			forget()

			-- Without a prepared reward the opening waits for GiftOpened
			if opening then
				showEarly(opening)
			end
		end),
		"Disconnect"
	)

	janitor:Add(
		network.GiftPrepared.On(function(preparation)
			if preparation.gift ~= gift then
				return
			end

			const openerId = preparation.openerId
			const opening: Opening = {
				gift = gift,
				openerId = openerId,
				rarity = preparation.rarity,
				coins = preparation.coins,
			}

			if openerId == Players.LocalPlayer.UserId then
				-- It can arrive after the player has let go
				if isHolding then
					prepared = opening
				end

				return
			end

			const secondsLeft = math.max(0, preparation.opensAt - workspace:GetServerTimeNow())

			otherHolds:Add(
				task.delay(secondsLeft, function()
					otherHolds:RemoveNoClean(openerId)

					-- Nobody cancels the hold of a player who has left the game
					if Players:GetPlayerByUserId(openerId) then
						showEarly(opening)
					end
				end),
				true,
				openerId
			)
		end),
		true
	)

	janitor:Add(
		network.GiftCancelled.On(function(cancellation)
			if cancellation.gift == gift then
				otherHolds:Remove(cancellation.openerId)
			end
		end),
		true
	)

	janitor:Add(
		network.GiftOpened.On(function(opening)
			if opening.gift ~= gift then
				return
			end

			const isShown = isUnconfirmed() and shownOpenerId == opening.openerId

			shownOpenerId = nil
			forget()
			otherHolds:Cleanup()

			if not isShown then
				opened.fire(opening)
			end
		end),
		true
	)

	return function()
		janitor:Destroy()
	end
end

const function start()
	Observers.observeTag(GiftConfig.Tag, setupGift, { workspace })
end

return {
	onOpened = opened.connect,
	start = start,
}
