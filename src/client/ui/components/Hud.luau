--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const CoinCounter = require(script.Parent.CoinCounter)
const CoinFlightStore = require(script.Parent.Parent.Parent.state.CoinFlightStore)
const CoinStore = require(script.Parent.Parent.Parent.state.CoinStore)
const useHeldValue = require(script.Parent.Parent.utilities.useHeldValue)

const e = React.createElement

export type Props = {
	coinIconRef: any,
}

const function Hud(props: Props)
	const isWaiting = ReactCharm.useAtom(CoinFlightStore.isWaiting)
	-- The number goes up once the first flying coin arrives
	const coins = useHeldValue(ReactCharm.useAtom(CoinStore.coins), isWaiting)

	return e("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.02, 0.06),
		Size = UDim2.fromScale(0.35, 0.06),
	}, {
		-- Mounted with the saved amount, so it doesn't count up from 0 after joining
		Coins = if coins then e(CoinCounter, { coins = coins, iconRef = props.coinIconRef }) else nil,
	})
end

return Hud
