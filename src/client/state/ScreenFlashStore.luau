--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Charm = require(ReplicatedStorage.Packages.Charm)

-- How many times the screen has flashed
const flashes = Charm.atom(0)

const function flash()
	flashes(flashes() + 1)
end

return {
	flashes = flashes,
	flash = flash,
}
