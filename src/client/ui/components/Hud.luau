--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const CoinCounter = require(script.Parent.CoinCounter)
const CoinStore = require(script.Parent.Parent.Parent.state.CoinStore)

const e = React.createElement

const function Hud()
	const coins = ReactCharm.useAtom(CoinStore.coins)

	return e("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.15, 0.05),
		Size = UDim2.fromScale(0.35, 0.06),
	}, {
		-- Mounted with the saved amount, so it doesn't count up from 0 after joining
		Coins = if coins then e(CoinCounter, { coins = coins }) else nil,
	})
end

return Hud
