--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const PickUpProps = require(script.Parent.Parent.Parent.utilities.PickUpProps)

const DEFAULT_PROPS: PickUpProps.Props = {
	Name = "ScreenGui",
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	Enabled = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}

const function ScreenGui(props: PickUpProps.Props)
	return React.createElement("ScreenGui", PickUpProps(DEFAULT_PROPS, props))
end

return ScreenGui
