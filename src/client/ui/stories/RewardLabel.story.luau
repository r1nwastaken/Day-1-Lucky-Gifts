--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const RewardLabel = require(script.Parent.Parent.components.RewardLabel)

const e = React.createElement

const SIZE = GiftConfig.RewardAnimation.Size

const controls = {
	rarity = UILabs.Choose({ "legendary", "epic", "rare", "common" }),
	coins = 500,
	isShown = true,
}

return UILabs.CreateReactStory({
	name = "RewardLabel",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	const rarity = GiftData.Rarities[props.controls.rarity]

	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.6),
	}, {
		AspectRatio = e("UIAspectRatioConstraint", { AspectRatio = SIZE.X / SIZE.Y }),
		Label = e(RewardLabel, {
			title = rarity.name,
			color = rarity.color,
			coins = props.controls.coins,
			isShown = props.controls.isShown,
			onHidden = function() end,
		}),
	})
end)
