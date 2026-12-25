--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const CoinCounter = require(script.Parent.CoinCounter)
const CoinFlightStore = require(script.Parent.Parent.Parent.state.CoinFlightStore)
const CoinStore = require(script.Parent.Parent.Parent.state.CoinStore)
const useHeldValue = require(script.Parent.Parent.utilities.useHeldValue)

const e = React.createElement

-- Pixels: keeps the counter readable on phones, larger screens are above it anyway
const MIN_SIZE = Vector2.new(288, 36)

export type Props = {
	coinIconRef: any,
}

const function Hud(props: Props)
	const isWaiting = ReactCharm.useAtom(CoinFlightStore.isWaiting)
	-- The number goes up once the first flying coin arrives
	const coins = useHeldValue(ReactCharm.useAtom(CoinStore.coins), isWaiting)

	return e("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.02, 0.03),
		Size = UDim2.fromScale(0.35, 0.06),
	}, {
		MinSize = e("UISizeConstraint", { MinSize = MIN_SIZE }),
		-- Mounted with the saved amount, so it doesn't count up from 0 after joining
		Coins = if coins then e(CoinCounter, { coins = coins, iconRef = props.coinIconRef }) else nil,
	})
end

return Hud
