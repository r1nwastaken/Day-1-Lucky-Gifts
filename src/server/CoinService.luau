--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Charm = require(ReplicatedStorage.Packages.Charm)
const CharmSync = require(ReplicatedStorage.Packages.CharmSync)
const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const PlayerData = require(script.Parent.PlayerData)
const SyncKeys = require(ReplicatedStorage.Shared.SyncKeys)

const function setupPlayer(player: Player)
	const janitor = Janitor.new()

	const function load()
		const data = PlayerData.WaitForData(player)

		-- Scribe kicks the player if the data can't be loaded
		if not data then
			return
		end

		const coins = Charm.atom(data.Coins.Get())

		janitor:Add(
			data.Coins.Observe(function(value: number)
				coins(value)
			end),
			true
		)
		CharmSync.server.addSignalsToClient(player, { [SyncKeys.coins(player.UserId)] = coins })
	end

	janitor:Add(task.spawn(load), true)
	janitor:Add(function()
		CharmSync.server.removeClient(player)
	end, true)

	return function()
		janitor:Destroy()
	end
end

-- Coins can be given only once the saved data of the player is loaded.
const function isReady(player: Player): boolean
	return PlayerData.GetState(player) == "Ready"
end

const function give(player: Player, amount: number)
	PlayerData.Get(player).Coins.Increment(amount)
end

const function start()
	Observers.observePlayer(setupPlayer)
end

return {
	give = give,
	isReady = isReady,
	start = start,
}
