--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const EffectImages = require(ReplicatedStorage.Shared.EffectImages)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Theme = require(script.Parent.Parent.Theme)
const useAppear = require(script.Parent.Parent.utilities.useAppear)
const useSpin = require(script.Parent.Parent.utilities.useSpin)

const e = React.createElement

const RAYS = GiftConfig.Rays
const IMAGE = EffectImages.Rays

export type Props = {
	color: Color3,
	isShown: boolean,
}

const function ignoreHidden() end

-- Rays that fill their parent and turn around its center.
const function Rays(props: Props)
	const scale = useAppear(props.isShown, Theme.Springs.Enter, ignoreHidden)
	const angle = useSpin(RAYS.SpinSpeed)

	return e("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = IMAGE.texture,
		ImageColor3 = props.color,
		ImageTransparency = RAYS.Transparency,
		Position = UDim2.fromScale(0.5, 0.5),
		Rotation = angle,
		Size = UDim2.fromScale(IMAGE.scale, IMAGE.scale),
	}, {
		Scale = e("UIScale", {
			Scale = scale:map(function(value: number)
				return math.max(0, value)
			end),
		}),
	})
end

return Rays
