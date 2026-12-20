--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftTimer = require(script.Parent.Parent.components.GiftTimer)

const e = React.createElement

const SIZE = GiftConfig.Timer.Size

const controls = {
	secondsLeft = UILabs.Slider(7, 0, GiftConfig.Cooldown, 1),
}

return UILabs.CreateReactStory({
	name = "GiftTimer",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.4),
	}, {
		AspectRatio = e("UIAspectRatioConstraint", { AspectRatio = SIZE.X / SIZE.Y }),
		Timer = e(GiftTimer, { secondsLeft = props.controls.secondsLeft }),
	})
end)
