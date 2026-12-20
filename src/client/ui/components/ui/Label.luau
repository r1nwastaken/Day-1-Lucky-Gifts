--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const PickUpProps = require(script.Parent.Parent.Parent.utilities.PickUpProps)
const Theme = require(script.Parent.Parent.Parent.Theme)

const e = React.createElement

const DEFAULT_PROPS: PickUpProps.Props = {
	BackgroundTransparency = 1,
	Font = Theme.Fonts.Body,
	Size = UDim2.fromScale(1, 1),
	TextColor3 = Theme.Colors.Snow,
	TextScaled = true,
}

-- Takes the properties of a TextLabel and `outlineColor`.
const function Label(props: PickUpProps.Props)
	const labelProps = PickUpProps(DEFAULT_PROPS, props)
	labelProps.outlineColor = nil

	return e("TextLabel", labelProps, {
		Outline = e("UIStroke", {
			Color = props.outlineColor or Theme.Colors.Outline,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = Theme.TextOutlineThickness,
		}),
		MinSize = e("UITextSizeConstraint", {
			MinTextSize = Theme.MinTextSize,
		}),
	})
end

return Label
