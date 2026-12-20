--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Assets)
const useSpring = require(script.Parent.utilities.useSpring)

const Theme = {
	Colors = {
		Black = Color3.new(0, 0, 0),
		Gold = Color3.fromRGB(255, 184, 28),
		Outline = Color3.fromRGB(56, 12, 32),
		Red = Color3.fromRGB(240, 48, 72),
		Snow = Color3.fromRGB(245, 250, 255),
		White = Color3.new(1, 1, 1),
	},

	Fonts = {
		Body = Enum.Font.FredokaOne,
		Pixel = Enum.Font.Arcade,
		Title = Enum.Font.LuckiestGuy,
	},

	Images = {
		Coin = Assets.images["coin-Sheet"],
	},

	-- The coin image has all frames in a row, the coin rests on the last one
	CoinSpin = {
		-- Pixels
		FrameSize = Vector2.new(128, 128),
		FrameCount = 6,
		FramesPerSecond = 12,
		-- How many times the coin spins when the number goes up
		Spins = 9,
	},

	-- Lighter at the top: multiplies the color of the panel it is on
	PanelGradient = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 215)),

	-- Relative to the outlined object, see Enum.StrokeSizingMode.ScaledSize
	OutlineThickness = 0.06,
	TextOutlineThickness = 0.1,

	CornerRadius = UDim.new(0.3, 0),
	MinTextSize = 9,

	-- A number that went up: how big it gets, the seconds it takes, and how it comes back
	Bounce = {
		Scale = 1.2,
		RiseTime = 0.08,
		Spring = { frequency = 3, dampingRatio = 0.4 } :: useSpring.SpringOptions,
	},

	Springs = {
		-- Numbers counting up: a lower frequency is slower
		Count = { frequency = 0.5, dampingRatio = 1 } :: useSpring.SpringOptions,
		Enter = { frequency = 2.5, dampingRatio = 0.5 } :: useSpring.SpringOptions,
		Exit = { frequency = 4, dampingRatio = 1 } :: useSpring.SpringOptions,
		Press = { frequency = 6, dampingRatio = 0.4 } :: useSpring.SpringOptions,
	},
}

return Theme
