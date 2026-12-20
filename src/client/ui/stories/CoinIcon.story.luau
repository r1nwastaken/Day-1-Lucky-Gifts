--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const CoinIcon = require(script.Parent.Parent.components.CoinIcon)
const Theme = require(script.Parent.Parent.Theme)

const e = React.createElement

const controls = {
	frame = UILabs.Slider(1, 1, Theme.CoinSpin.FrameCount, 1),
}

return UILabs.CreateReactStory({
	name = "CoinIcon",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	const frame, setFrame = React.useBinding(1)

	React.useEffect(function()
		setFrame(props.controls.frame)
	end, { props.controls.frame })

	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.4, 0.4),
	}, {
		AspectRatio = e("UIAspectRatioConstraint", { AspectRatio = 1 }),
		Coin = e(CoinIcon, { frame = frame }),
	})
end)
