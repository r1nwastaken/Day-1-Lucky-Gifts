--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const Rays = require(script.Parent.Rays)
const RewardLabel = require(script.Parent.RewardLabel)
const RewardStore = require(script.Parent.Parent.Parent.state.RewardStore)
const Theme = require(script.Parent.Parent.Theme)
const UIComponents = require(script.Parent.ui)
const useHold = require(script.Parent.Parent.utilities.useHold)

const Billboard = UIComponents.Billboard

const e = React.createElement

const ANIMATION = GiftConfig.RewardAnimation
const RAYS = GiftConfig.Rays

type Props = {
	id: number,
	reward: RewardStore.Reward,
}

const function RewardBillboard(props: Props)
	const id = props.id
	const reward = props.reward
	const rarity = GiftData.Rarities[reward.rarity]
	const isShown, setIsShown = React.useState(true)
	const rise = useHold(true, ANIMATION.RiseTime, ANIMATION.RiseEasing, Theme.Springs.Exit)

	const onHidden = React.useCallback(function()
		RewardStore.remove(id)
	end, { id })

	React.useEffect(function()
		const thread = task.delay(ANIMATION.RiseTime + ANIMATION.StayTime, function()
			setIsShown(false)
		end)

		return function()
			-- The thread itself can be the one that unmounts the label
			if coroutine.status(thread) == "suspended" then
				task.cancel(thread)
			end
		end
	end, {})

	const label = e(Billboard, {
		Adornee = reward.gift.Box,
		-- Starts inside the box, so the walls have to cover it
		AlwaysOnTop = false,
		Size = UDim2.fromScale(ANIMATION.Size.X, ANIMATION.Size.Y),
		StudsOffsetWorldSpace = rise:map(function(progress: number)
			return Vector3.yAxis * ANIMATION.RiseHeight * progress
		end),
	}, {
		Label = e(RewardLabel, {
			title = rarity.name,
			color = rarity.color,
			coins = reward.coins,
			isShown = isShown,
			onHidden = onHidden,
		}),
	})
	const rays = e(Billboard, {
		Adornee = reward.gift.Box,
		-- Behind the gift, so the gift has to cover it
		AlwaysOnTop = false,
		Size = UDim2.fromScale(RAYS.Size, RAYS.Size),
		StudsOffset = Vector3.zAxis * -RAYS.Distance,
	}, {
		Rays = e(Rays, { color = rarity.color, isShown = isShown }),
	})

	return e(React.Fragment, nil, {
		Label = label,
		Rays = if rarity.hasRays then rays else nil,
	})
end

const function RewardBillboards()
	const rewards = ReactCharm.useAtom(RewardStore.rewards)
	const billboards: { [string]: any } = {}

	for id, reward in rewards do
		billboards[`Reward{id}`] = e(RewardBillboard, { id = id, reward = reward })
	end

	return e(React.Fragment, nil, billboards)
end

return RewardBillboards
