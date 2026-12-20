--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Charm = require(ReplicatedStorage.Packages.Charm)

-- Coins of the local player, nil until the server sends them
const coins = Charm.atom(nil :: number?)

return { coins = coins }
