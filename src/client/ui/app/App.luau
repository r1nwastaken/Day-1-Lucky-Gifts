--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const CoinFlights = require(script.Parent.Parent.components.CoinFlights)
const GiftTimers = require(script.Parent.Parent.components.GiftTimers)
const Hud = require(script.Parent.Parent.components.Hud)
const PromptBillboards = require(script.Parent.Parent.components.PromptBillboards)
const RewardBillboards = require(script.Parent.Parent.components.RewardBillboards)
const UIComponents = require(script.Parent.Parent.components.ui)

const ScreenGui = UIComponents.ScreenGui

const e = React.createElement

const function App()
	const coinIconRef = React.useRef(nil :: GuiObject?)

	return e(React.Fragment, nil, {
		Hud = e(ScreenGui, {}, { Content = e(Hud, { coinIconRef = coinIconRef }) }),
		-- Covers the whole screen, because a flight starts at a position in the viewport of the camera
		CoinFlights = e(ScreenGui, { DisplayOrder = 1, ScreenInsets = Enum.ScreenInsets.None }, {
			Content = e(CoinFlights, { targetRef = coinIconRef }),
		}),
		Prompts = e(PromptBillboards),
		Rewards = e(RewardBillboards),
		Timers = e(GiftTimers),
	})
end

return App
