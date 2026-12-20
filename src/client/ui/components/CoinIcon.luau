--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const PickUpProps = require(script.Parent.Parent.utilities.PickUpProps)
const Theme = require(script.Parent.Parent.Theme)

const SPIN = Theme.CoinSpin

const DEFAULT_PROPS: PickUpProps.Props = {
	BackgroundTransparency = 1,
	Image = Theme.Images.Coin,
	ImageRectSize = SPIN.FrameSize,
	-- Keeps the pixel art sharp
	ResampleMode = Enum.ResamplerMode.Pixelated,
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromScale(1, 1),
}

-- Takes the properties of an ImageLabel and `frame`: a binding with the number of the frame of the spin, from 1.
const CoinIcon = React.forwardRef(function(props: PickUpProps.Props, ref)
	const imageProps = PickUpProps(DEFAULT_PROPS, props)
	imageProps.frame = nil
	imageProps.ref = ref
	imageProps.ImageRectOffset = props.frame:map(function(index: number)
		return Vector2.new((index - 1) * SPIN.FrameSize.X, 0)
	end)

	return React.createElement("ImageLabel", imageProps)
end)

return CoinIcon
