--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftTimer = require(script.Parent.GiftTimer)
const TimerStore = require(script.Parent.Parent.Parent.state.TimerStore)
const Types = require(ReplicatedStorage.Shared.Types)
const UIComponents = require(script.Parent.ui)
const useCountdown = require(script.Parent.Parent.utilities.useCountdown)

const Billboard = UIComponents.Billboard

const e = React.createElement

const TIMER = GiftConfig.Timer

type Props = {
	gift: Types.LuckyGift,
	nextOpenAt: number,
}

const function GiftTimerBillboard(props: Props)
	const secondsLeft = useCountdown(props.nextOpenAt)
	const offset = if secondsLeft == 0 then TIMER.ReadyOffset else TIMER.CooldownOffset

	return e(Billboard, {
		Adornee = props.gift.prompt,
		AlwaysOnTop = false,
		MaxDistance = TIMER.MaxDistance,
		Size = UDim2.fromScale(TIMER.Size.X, TIMER.Size.Y),
		StudsOffsetWorldSpace = Vector3.yAxis * offset,
	}, {
		Timer = e(GiftTimer, { secondsLeft = secondsLeft }),
	})
end

const function GiftTimers()
	const timers = ReactCharm.useAtom(TimerStore.timers)
	const billboards: { [string]: any } = {}

	for gift, timer in timers do
		billboards[`Timer{timer.id}`] = e(GiftTimerBillboard, { gift = gift, nextOpenAt = timer.nextOpenAt })
	end

	return e(React.Fragment, nil, billboards)
end

return GiftTimers
