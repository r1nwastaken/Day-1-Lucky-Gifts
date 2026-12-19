--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const PromptCard = require(script.Parent.Parent.components.PromptCard)

const e = React.createElement

const controls = {
	actionText = "Open",
	keyText = "E",
	isShown = true,
	isHolding = false,
	isPressed = false,
	holdDuration = GiftConfig.HoldDuration,
}

return UILabs.CreateReactStory({
	name = "PromptCard",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.4, 0.4),
	}, {
		AspectRatio = e("UIAspectRatioConstraint", { AspectRatio = 6 / 1.9 }),
		Card = e(PromptCard, {
			actionText = props.controls.actionText,
			keyText = props.controls.keyText,
			isShown = props.controls.isShown,
			isHolding = props.controls.isHolding,
			isPressed = props.controls.isPressed,
			holdDuration = props.controls.holdDuration,
			onHidden = function() end,
		}),
	})
end)
