--!strict

const RewardStore = require(script.Parent.state.RewardStore)
const network = require(script.Parent.network)

const function start()
	network.GiftOpened.On(function(opening)
		RewardStore.show({ gift = opening.gift :: any, rarity = opening.rarity, coins = opening.coins })
	end)
end

return { start = start }
