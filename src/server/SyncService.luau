--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const CharmSync = require(ReplicatedStorage.Packages.CharmSync)

const network = require(script.Parent.network)

const function start()
	CharmSync.server.connect(function(player, payloads)
		network.StateSynced.Fire(player, payloads)
	end)
end

return { start = start }
