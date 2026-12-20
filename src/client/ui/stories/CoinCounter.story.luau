--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const CoinCounter = require(script.Parent.Parent.components.CoinCounter)

const e = React.createElement

const controls = {
	coins = 1250,
}

return UILabs.CreateReactStory({
	name = "CoinCounter",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.2),
	}, {
		Counter = e(CoinCounter, { coins = props.controls.coins }),
	})
end)
