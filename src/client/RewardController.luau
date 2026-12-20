--!strict

const Players = game:GetService("Players")

const CoinFlightStore = require(script.Parent.state.CoinFlightStore)
const RewardStore = require(script.Parent.state.RewardStore)
const getViewportPosition = require(script.Parent.utilities.getViewportPosition)
const network = require(script.Parent.network)

const function start()
	network.GiftOpened.On(function(opening)
		-- Everyone sees the label, the coins are only for the one who opened the gift
		RewardStore.show({
			gift = opening.gift :: any,
			rarity = opening.rarity,
			coins = opening.coins,
		})

		if opening.opener == Players.LocalPlayer then
			const camera = workspace.CurrentCamera :: Camera

			CoinFlightStore.launch(getViewportPosition(camera, opening.gift:GetPivot().Position))
		end
	end)
end

return { start = start }
