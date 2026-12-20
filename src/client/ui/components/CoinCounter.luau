--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const CoinIcon = require(script.Parent.CoinIcon)
const Theme = require(script.Parent.Parent.Theme)
const UIComponents = require(script.Parent.ui)
const formatNumber = require(ReplicatedStorage.Shared.utilities.formatNumber)
const useBounce = require(script.Parent.Parent.utilities.useBounce)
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
	-- Gets the image of the coin, so that flying coins know where to land
	iconRef: any?,
}

const function CoinCounter(props: Props)
	const count = useSpring(props.coins, props.coins, Theme.Springs.Count)
	const frame = useFlipbook(SPIN.FrameCount, SPIN.FramesPerSecond, SPIN.Spins, props.coins)
	const bounce = useBounce(props.coins)

	return e("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromScale(1, 1),
	}, {
		AspectRatio = e("UIAspectRatioConstraint", { AspectRatio = ASPECT_RATIO }),
		Bounce = e("UIScale", { Scale = bounce }),
		Icon = e(CoinIcon, {
			frame = frame,
			ref = props.iconRef,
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
