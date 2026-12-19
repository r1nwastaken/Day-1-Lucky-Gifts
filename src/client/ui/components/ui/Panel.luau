--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const Theme = require(script.Parent.Parent.Parent.Theme)

const e = React.createElement

type Binding = typeof((React.useBinding(0)))

export type Props = {
	color: Color3,
	depth: number,
	press: Binding?,
	children: any,
}

const function Outline()
	return e("UIStroke", {
		Color = Theme.Colors.Outline,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		Thickness = Theme.OutlineThickness,
	})
end

const function Corner()
	return e("UICorner", { CornerRadius = Theme.CornerRadius })
end

const function Panel(props: Props)
	const depth = props.depth
	const size = UDim2.fromScale(1, 1 - depth)

	return e(React.Fragment, nil, {
		Shadow = e("Frame", {
			BackgroundColor3 = Theme.Colors.Outline,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, depth),
			Size = size,
		}, {
			Corner = e(Corner),
			Outline = e(Outline),
		}),
		Face = e("Frame", {
			BackgroundColor3 = props.color,
			BorderSizePixel = 0,
			Position = if props.press
				then props.press:map(function(press: number)
					return UDim2.fromScale(0, depth * press)
				end)
				else UDim2.fromScale(0, 0),
			Size = size,
			ZIndex = 2,
		}, {
			Corner = e(Corner),
			Outline = e(Outline),
			Gradient = e("UIGradient", {
				Color = Theme.PanelGradient,
				Rotation = 90,
			}),
			Content = e(React.Fragment, nil, props.children),
		}),
	})
end

return Panel
