--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const CoinFlightStore = require(script.Parent.Parent.Parent.state.CoinFlightStore)
const FlyingCoins = require(script.Parent.FlyingCoins)
const SoundController = require(script.Parent.Parent.Parent.SoundController)
const SoundData = require(ReplicatedStorage.Shared.SoundData)

const e = React.createElement

type Ref = { current: GuiObject? }

export type Props = {
	-- The image the coins fly to
	targetRef: Ref,
}

const function playTick()
	SoundController.playRandom(SoundData.CounterTick)
end

-- Fills its parent, which has to cover the whole screen.
const function CoinFlights(props: Props)
	const flights = ReactCharm.useAtom(CoinFlightStore.flights)
	const layerRef: Ref = React.useRef(nil :: GuiObject?)

	const starts = React.useMemo(function()
		const positions: { [number]: Vector2 } = {}

		for id, flight in flights do
			positions[id] = flight.from
		end

		return positions
	end, { flights })

	const function getTarget(): Vector2
		const layer = layerRef.current
		const target = props.targetRef.current

		if not layer or not target then
			return Vector2.zero
		end

		return (target.AbsolutePosition + target.AbsoluteSize / 2 - layer.AbsolutePosition) / layer.AbsoluteSize
	end

	return e("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ref = layerRef,
	}, {
		Coins = e(FlyingCoins, {
			starts = starts,
			getTarget = getTarget,
			onCoinLanded = playTick,
			onFirstLanded = CoinFlightStore.land,
			onAllLanded = CoinFlightStore.remove,
		}),
	})
end

return CoinFlights
