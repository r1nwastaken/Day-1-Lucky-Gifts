--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const CharmSync = require(ReplicatedStorage.Packages.CharmSync)

const CoinStore = require(script.Parent.state.CoinStore)
const SyncKeys = require(ReplicatedStorage.Shared.SyncKeys)
const network = require(script.Parent.network)

const function start()
	CharmSync.client.addSignals({ [SyncKeys.coins(Players.LocalPlayer.UserId)] = CoinStore.coins })
	network.StateSynced.On(function(payloads)
		CharmSync.client.patch(payloads :: any)
	end)
end

return { start = start }
