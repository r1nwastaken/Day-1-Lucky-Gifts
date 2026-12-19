--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const PickUpProps = require(script.Parent.Parent.Parent.utilities.PickUpProps)

const DEFAULT_PROPS: PickUpProps.Props = {
	ClipsDescendants = false,
	LightInfluence = 0,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}

const function Billboard(props: PickUpProps.Props)
	return React.createElement("BillboardGui", PickUpProps(DEFAULT_PROPS, props))
end

return Billboard
