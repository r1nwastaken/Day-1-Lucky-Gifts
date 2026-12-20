--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const ScreenFlash = require(script.Parent.Parent.components.ScreenFlash)

const controls = {
	-- Flashes when this goes up
	flashes = UILabs.Slider(0, 0, 20, 1),
}

return UILabs.CreateReactStory({
	name = "ScreenFlash",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	return React.createElement(ScreenFlash, { flashes = props.controls.flashes })
end)
