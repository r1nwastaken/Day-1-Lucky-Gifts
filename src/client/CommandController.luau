--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Conch = require(ReplicatedStorage.Packages.Conch)
const ConchUI = require(ReplicatedStorage.Packages.ConchUI)

const CONSOLE_KEY = Enum.KeyCode.F4

-- The server decides who gets the commands, see CommandService.
const function start()
	Conch.initiate_default_lifecycle()
	ConchUI.bind_to(CONSOLE_KEY)
end

return { start = start }
