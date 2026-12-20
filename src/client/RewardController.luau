--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const CoinFlightStore = require(script.Parent.state.CoinFlightStore)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const OpeningController = require(script.Parent.OpeningController)
const RewardStore = require(script.Parent.state.RewardStore)
const ScreenFlashStore = require(script.Parent.state.ScreenFlashStore)
const getViewportPosition = require(script.Parent.utilities.getViewportPosition)

const function start()
	OpeningController.onOpened(function(opening)
		-- Everyone sees the label, the coins and the flash are only for the one who opened the gift
		RewardStore.show({
			gift = opening.gift :: any,
			rarity = opening.rarity,
			coins = opening.coins,
		})

		if opening.openerId == Players.LocalPlayer.UserId then
			const camera = workspace.CurrentCamera :: Camera

			CoinFlightStore.launch(getViewportPosition(camera, opening.gift:GetPivot().Position))

			if GiftData.Rarities[opening.rarity].hasScreenFlash then
				ScreenFlashStore.flash()
			end
		end
	end)
end

return { start = start }
