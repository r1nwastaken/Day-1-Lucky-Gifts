--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const Theme = require(script.Parent.Parent.Theme)
const UIComponents = require(script.Parent.ui)
const formatTime = require(ReplicatedStorage.Shared.utilities.formatTime)
const useBounce = require(script.Parent.Parent.utilities.useBounce)

const Label = UIComponents.Label

const e = React.createElement

export type Props = {
	-- Whole seconds, 0 is ready
	secondsLeft: number,
}

const function GiftTimer(props: Props)
	const isReady = props.secondsLeft == 0
	const bounce = useBounce(if isReady then 1 else 0)

	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		-- Leaves room for the bounce
		Size = UDim2.fromScale(0.8, 0.8),
	}, {
		Bounce = e("UIScale", { Scale = bounce }),
		Text = e(Label, {
			Text = if isReady then "READY!" else formatTime(props.secondsLeft),
			TextColor3 = if isReady then Theme.Colors.Gold else Theme.Colors.Snow,
		}),
	})
end

return GiftTimer
