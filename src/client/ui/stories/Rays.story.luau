--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const GiftData = require(ReplicatedStorage.Shared.GiftData)
const Rays = require(script.Parent.Parent.components.Rays)

const e = React.createElement

const controls = {
	rarity = UILabs.Choose({ "legendary", "epic", "rare", "common" }),
	isShown = true,
}

return UILabs.CreateReactStory({
	name = "Rays",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.6),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
	}, {
		Rays = e(Rays, {
			color = GiftData.Rarities[props.controls.rarity].color,
			isShown = props.controls.isShown,
		}),
	})
end)
