--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

const AdminIds = require(script.Parent.AdminIds)
const CoinService = require(script.Parent.CoinService)
const Conch = require(ReplicatedStorage.Packages.Conch)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const GiftService = require(script.Parent.GiftService)
const Observers = require(ReplicatedStorage.Packages.Observers)
const Types = require(ReplicatedStorage.Shared.Types)
const findNearest = require(script.Parent.utilities.findNearest)
const formatNumber = require(ReplicatedStorage.Shared.utilities.formatNumber)

const ADMIN_ROLE = "admin"
-- Conch lets everyone run a command that has no permissions, so every command needs this one
const COMMAND_PERMISSION = "use-gift-commands"

const function isAdmin(player: Player): boolean
	return RunService:IsStudio() or table.find(AdminIds, player.UserId) ~= nil
end

const function setupPlayer(player: Player)
	if isAdmin(player) then
		Conch.give_roles(Conch.get_user(player), ADMIN_ROLE)
	end

	return nil
end

const function getExecutor(): Player?
	const context = Conch.get_command_context()

	return if context then context.executor.player or nil else nil
end

const function giveCoins(player: Player, amount: number)
	if amount <= 0 or amount % 1 ~= 0 then
		Conch.log("error", "The amount has to be a whole number above 0")
		return
	end

	if not CoinService.isReady(player) then
		Conch.log("error", `The data of {player.Name} isn't loaded yet`)
		return
	end

	CoinService.give(player, amount)
	Conch.log("success", `Gave {formatNumber(amount)} coins to {player.Name}`)
end

const function getGiftPosition(gift: Types.LuckyGift): Vector3
	return gift:GetPivot().Position
end

const function resetCooldown()
	const executor = getExecutor()
	const character = if executor then executor.Character else nil
	const gift = if character
		then findNearest(GiftService.getGifts(), character:GetPivot().Position, getGiftPosition)
		else nil

	if not gift then
		Conch.log("error", "There is no gift near you")
		return
	end

	GiftService.resetCooldown(gift)
	Conch.log("success", "The nearest gift is ready")
end

const function forceRarity(id: string)
	const executor = getExecutor()
	const rarity = GiftData.Rarities[id]

	if not executor or not rarity then
		Conch.log("error", `There is no rarity "{id}"`)
		return
	end

	GiftService.forceNextRarity(executor, rarity)
	Conch.log("success", `Your next gift is {rarity.name}`)
end

const function registerCommands()
	const rarityIds: { string } = {}

	for _, rarity in GiftData.RarityList do
		table.insert(rarityIds, rarity.id)
	end

	const rarityArgument = Conch.args.static_enum_from_array(rarityIds, "rarity", "Rarity of your next gift")

	Conch.register("give-coins", {
		description = "Gives coins to a player",
		permissions = { COMMAND_PERMISSION },
		arguments = function()
			return Conch.args.player("player", "Who gets the coins"), Conch.args.number("amount", "How many coins")
		end,
		callback = giveCoins,
	})
	Conch.register("reset-cooldown", {
		description = "Makes the gift nearest to you ready to open",
		permissions = { COMMAND_PERMISSION },
		arguments = function() end,
		callback = resetCooldown,
	})
	Conch.register("force-rarity", {
		description = "Sets the rarity of the next gift you open",
		permissions = { COMMAND_PERMISSION },
		arguments = function()
			return rarityArgument()
		end,
		callback = forceRarity,
	})
end

const function start()
	-- Creates the remotes, the rest of Conch needs them
	Conch.initiate_default_lifecycle()
	Conch.set_role_permissions(ADMIN_ROLE, COMMAND_PERMISSION)
	registerCommands()
	Observers.observePlayer(setupPlayer)
end

return { start = start }
