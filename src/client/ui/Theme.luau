--!strict

const useSpring = require(script.Parent.utilities.useSpring)

const Theme = {
	Colors = {
		Gold = Color3.fromRGB(255, 184, 28),
		Outline = Color3.fromRGB(56, 12, 32),
		Red = Color3.fromRGB(240, 48, 72),
		Snow = Color3.fromRGB(245, 250, 255),
	},

	Fonts = {
		Body = Enum.Font.FredokaOne,
		Title = Enum.Font.LuckiestGuy,
	},

	-- Lighter at the top: multiplies the color of the panel it is on
	PanelGradient = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 215)),

	-- Relative to the outlined object, see Enum.StrokeSizingMode.ScaledSize
	OutlineThickness = 0.06,
	TextOutlineThickness = 0.1,

	CornerRadius = UDim.new(0.3, 0),
	MinTextSize = 9,

	Springs = {
		Enter = { frequency = 2.5, dampingRatio = 0.5 } :: useSpring.SpringOptions,
		Exit = { frequency = 4, dampingRatio = 1 } :: useSpring.SpringOptions,
		Press = { frequency = 6, dampingRatio = 0.4 } :: useSpring.SpringOptions,
	},
}

return Theme
