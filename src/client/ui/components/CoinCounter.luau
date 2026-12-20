--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const Theme = require(script.Parent.Parent.Theme)
const UIComponents = require(script.Parent.ui)
const formatNumber = require(ReplicatedStorage.Shared.utilities.formatNumber)
const useFlipbook = require(script.Parent.Parent.utilities.useFlipbook)
const useSpring = require(script.Parent.Parent.utilities.useSpring)

const Label = UIComponents.Label

const e = React.createElement

-- Width relative to the height
const ASPECT_RATIO = 8
const ICON_WIDTH = 1 / ASPECT_RATIO
const GAP = 0.25 / ASPECT_RATIO

const SPIN = Theme.CoinSpin

export type Props = {
	coins: number,
}

const function CoinCounter(props: Props)
	const count = useSpring(props.coins, props.coins, Theme.Springs.Count)
	const frame = useFlipbook(SPIN.FrameCount, SPIN.FramesPerSecond, SPIN.Spins, props.coins)

	return e("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, {
		AspectRatio = e("UIAspectRatioConstraint", { AspectRatio = ASPECT_RATIO }),
		Icon = e("ImageLabel", {
			BackgroundTransparency = 1,
			Image = Theme.Images.Coin,
			ImageRectOffset = frame:map(function(index: number)
				return Vector2.new((index - 1) * SPIN.FrameSize.X, 0)
			end),
			ImageRectSize = SPIN.FrameSize,
			-- Keeps the pixel art sharp
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(ICON_WIDTH, 1),
		}),
		Amount = e(Label, {
			AnchorPoint = Vector2.new(0, 0.5),
			Font = Theme.Fonts.Pixel,
			Position = UDim2.fromScale(ICON_WIDTH + GAP, 0.5),
			Size = UDim2.fromScale(1 - ICON_WIDTH - GAP, 0.7),
			outlineColor = Theme.Colors.Black,
			Text = count:map(function(value: number)
				return formatNumber(math.round(value))
			end),
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
	})
end

return CoinCounter
