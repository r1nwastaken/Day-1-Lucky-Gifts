--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Scribe = require(ReplicatedStorage.Packages.Scribe)

-- Saved data of the players. Clients get it through CharmSync, so Scribe doesn't replicate it.
const PlayerData = Scribe({
	Template = {
		Coins = Scribe.ServerOnly(Scribe.Int(0, { Min = 0 })),
	},
	ProfileStoreIndex = "PlayerData",
	ProfileKeyPrefix = "Player_",
})

return PlayerData.Server
