--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

type Node = { [string]: any }

local projectPath, builtPath, placePath = process.args[1], process.args[2], process.args[3]
assert(projectPath and builtPath and placePath, "usage: update-place <project.json> <built.rbxl> <place.rbxl>")

local function replaceCode(node: Node, source: any, target: any)
	for name, child in node do
		if string.sub(name, 1, 1) == "$" then
			continue
		end

		local new = source:FindFirstChild(name)
		assert(new, `{name} is in the project but not in the built place`)
		local old = target:FindFirstChild(name)

		if old and child["$path"] == nil then
			replaceCode(child, new, old)
			continue
		end

		if old then
			old:Destroy()
		end
		new.Parent = target
		print(`updated {name}`)
	end
end

if fs.isFile(`{placePath}.lock`) then
	fs.removeFile(builtPath)
	print(`{placePath} is open in Studio. Close it first, or use "just serve" to sync the code live.`)
	print(`If it isn't open, delete {placePath}.lock and try again.`)
	process.exit(1)
end

if not fs.isFile(placePath) then
	fs.move(builtPath, placePath)
	print(`created {placePath}`)
	process.exit(0)
end

local place = roblox.deserializePlace(fs.readFile(placePath))
local built = roblox.deserializePlace(fs.readFile(builtPath))
replaceCode(serde.decode("json", fs.readFile(projectPath)).tree, built, place)

local updated = roblox.serializePlace(place)
fs.copy(placePath, (string.gsub(placePath, "%.rbxl$", ".backup.rbxl")), true)
fs.writeFile(placePath, updated)
fs.removeFile(builtPath)
