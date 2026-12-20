--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

const React = require(ReplicatedStorage.Packages.React)
const Ripple = require(ReplicatedStorage.Packages.Ripple)

const CoinIcon = require(script.Parent.CoinIcon)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Theme = require(script.Parent.Parent.Theme)
const createPool = require(script.Parent.Parent.Parent.utilities.createPool)
const randomInRange = require(script.Parent.Parent.Parent.utilities.randomInRange)

const e = React.createElement

const CONFIG = GiftConfig.FlyingCoins
const FRAME_COUNT = Theme.CoinSpin.FrameCount
const ALL_DIRECTIONS = NumberRange.new(0, 2 * math.pi)

type Binding = typeof((React.useBinding(0)))

type Coin = {
	-- The part of the flight that is behind, from 0 to 1; the coin is hidden at both ends
	progress: Binding,
	tween: typeof(Ripple.createTween(0)),
	from: Vector2,
	burst: Vector2,
	to: Vector2,
	onLanded: () -> (),
}

type Starts = { [number]: Vector2 }

export type Props = {
	-- Where each group of coins starts, relative to the parent. A new id launches a new group.
	starts: Starts,
	-- Where the coins fly, relative to the parent
	getTarget: () -> Vector2,
	-- Runs for every coin
	onCoinLanded: () -> (),
	-- The first coin of the group has arrived, then the last one
	onFirstLanded: (id: number) -> (),
	onAllLanded: (id: number) -> (),
}

const function createCoin(): Coin
	const progress, setProgress = React.createBinding(0)
	const tween = Ripple.createTween(0, { easing = "linear" })
	const coin: Coin = {
		progress = progress,
		tween = tween,
		from = Vector2.zero,
		burst = Vector2.zero,
		to = Vector2.zero,
		onLanded = function() end,
	}

	tween:onChange(function(value)
		setProgress(value)
	end)
	tween:onComplete(function()
		coin.onLanded()
	end)

	return coin
end

-- The coin jumps out of the gift, then speeds up toward the counter.
const function getPosition(coin: Coin, progress: number): UDim2
	const burstTime = math.clamp(progress / CONFIG.BurstPart, 0, 1)
	const flyTime = math.clamp((progress - CONFIG.BurstPart) / (1 - CONFIG.BurstPart), 0, 1)
	const burst = TweenService:GetValue(burstTime, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	const fly = TweenService:GetValue(flyTime, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
	const position = (coin.from + coin.burst * burst):Lerp(coin.to, fly)

	return UDim2.fromScale(position.X, position.Y)
end

const function CoinImage(props: { coin: Coin })
	const coin = props.coin

	return e(CoinIcon, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = coin.progress:map(function(progress: number)
			return getPosition(coin, progress)
		end),
		Size = coin.progress:map(function(progress: number)
			const size = CONFIG.Size * math.lerp(1, CONFIG.EndScale, progress)

			return UDim2.fromScale(size, size)
		end),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Visible = coin.progress:map(function(progress: number)
			return progress > 0 and progress < 1
		end),
		frame = coin.progress:map(function(progress: number)
			return math.floor(progress * CONFIG.Spins * FRAME_COUNT) % FRAME_COUNT + 1
		end),
	})
end

const function FlyingCoins(props: Props)
	const pool: createPool.Pool<Coin> = React.useMemo(function()
		return createPool(CONFIG.Count * CONFIG.MaxFlights, createCoin)
	end, {})
	const launched = React.useRef({} :: Starts)

	const function launch(id: number, from: Vector2)
		const to = props.getTarget()
		local inAir = 0

		for index = 1, CONFIG.Count do
			const coin: Coin? = pool.take()

			if not coin then
				break
			end

			const angle = randomInRange(ALL_DIRECTIONS)

			inAir += 1
			coin.from = from
			coin.burst = Vector2.new(math.cos(angle), math.sin(angle)) * randomInRange(CONFIG.BurstDistance)
			coin.to = to
			coin.onLanded = function()
				inAir -= 1
				pool.release(coin)
				props.onCoinLanded()

				if index == 1 then
					props.onFirstLanded(id)
				end

				if inAir == 0 then
					props.onAllLanded(id)
				end
			end

			coin.tween:setPosition(0)
			coin.tween:setGoal(1, { duration = CONFIG.FlyTime + (index - 1) * CONFIG.Stagger })
		end

		-- The pool was empty, so nothing is going to arrive
		if inAir == 0 then
			props.onAllLanded(id)
		end
	end

	React.useEffect(function()
		for _, coin in pool.items do
			coin.tween:start()
		end

		return function()
			for _, coin in pool.items do
				coin.tween:destroy()
			end
		end
	end, {})

	React.useEffect(function()
		const previous = launched.current :: Starts
		launched.current = props.starts

		for id, from in props.starts do
			if not previous[id] then
				launch(id, from)
			end
		end
	end, { props.starts })

	const images: { [string]: any } = {}

	for index, coin in pool.items do
		images[`Coin{index}`] = e(CoinImage, { coin = coin })
	end

	return e(React.Fragment, nil, images)
end

return FlyingCoins
