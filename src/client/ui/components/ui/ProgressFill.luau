--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const Theme = require(script.Parent.Parent.Parent.Theme)

const e = React.createElement

const EDGE = 0.005

type Binding = typeof((React.useBinding(0)))

export type Props = {
	color: Color3,
	progress: Binding,
}

const function getTransparency(progress: number): NumberSequence
	if progress <= 0 then
		return NumberSequence.new(1)
	elseif progress >= 1 - EDGE then
		return NumberSequence.new(0)
	end

	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(progress, 0),
		NumberSequenceKeypoint.new(progress + EDGE, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
end

const function ProgressFill(props: Props)
	return e("Frame", {
		BackgroundColor3 = props.color,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, {
		Corner = e("UICorner", { CornerRadius = Theme.CornerRadius }),
		Reveal = e("UIGradient", { Transparency = props.progress:map(getTransparency) }),
	})
end

return ProgressFill
