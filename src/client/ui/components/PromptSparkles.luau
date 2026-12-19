--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const Assets = require(ReplicatedStorage.Shared.Assets)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Theme = require(script.Parent.Parent.Theme)

const e = React.createElement

const ANIMATION = GiftConfig.PromptAnimation
const SPARKLES = ANIMATION.Sparkles
const TEXTURE = Content.fromUri(Assets.images["sparkle lucky gift ui"])
const COLOR = ColorSequence.new(Theme.Colors.Snow, Theme.Colors.Gold)

type Binding = typeof((React.useBinding(0)))

export type Props = {
	isEmitting: boolean,
	strength: Binding,
}

const function PromptSparkles(props: Props)
	const height, setHeight = React.useBinding(0)

	return e("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),

		[React.Change.AbsoluteSize] = function(frame: Frame)
			setHeight(frame.AbsoluteSize.Y)
		end,
	}, {
		Emitter = e("ParticleEmitter2D", {
			Color = COLOR,
			Drag = SPARKLES.Drag,
			EmissionMode = Enum.ParticleEmitter2DEmissionMode.BoundingBox,
			EmissionSpread = props.strength:map(function(strength: number)
				return Vector2.one * math.max(0, (ANIMATION.EndScale - 1) * strength)
			end),
			Enabled = props.isEmitting,
			Lifetime = SPARKLES.Lifetime,
			LightInfluence = 0,
			Rate = props.strength:map(function(strength: number)
				return math.lerp(SPARKLES.StartRate, SPARKLES.EndRate, math.clamp(strength, 0, 1))
			end),
			RotSpeed = SPARKLES.RotSpeed,
			Rotation = NumberRange.new(0, 360),
			Size = height:map(function(pixels: number)
				const size = pixels * SPARKLES.Size / 2

				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.2, size),
					NumberSequenceKeypoint.new(1, 0),
				})
			end),
			Speed = height:map(function(pixels: number)
				return NumberRange.new(pixels * SPARKLES.Speed.Min, pixels * SPARKLES.Speed.Max)
			end),
			SpreadAngle = 360,
			TextureContent = TEXTURE,
		}),
	})
end

return PromptSparkles
