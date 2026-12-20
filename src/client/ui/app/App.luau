--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const CoinFlights = require(script.Parent.Parent.components.CoinFlights)
const GiftTimers = require(script.Parent.Parent.components.GiftTimers)
const Hud = require(script.Parent.Parent.components.Hud)
const PromptBillboards = require(script.Parent.Parent.components.PromptBillboards)
const RewardBillboards = require(script.Parent.Parent.components.RewardBillboards)
const ScreenFlash = require(script.Parent.Parent.components.ScreenFlash)
const ScreenFlashStore = require(script.Parent.Parent.Parent.state.ScreenFlashStore)
const UIComponents = require(script.Parent.Parent.components.ui)

const ScreenGui = UIComponents.ScreenGui

const e = React.createElement

const function App()
	const coinIconRef = React.useRef(nil :: GuiObject?)
	const flashes = ReactCharm.useAtom(ScreenFlashStore.flashes)

	return e(React.Fragment, nil, {
		Hud = e(ScreenGui, {}, { Content = e(Hud, { coinIconRef = coinIconRef }) }),
		-- Covers the whole screen, because a flight starts at a position in the viewport of the camera
		CoinFlights = e(ScreenGui, { DisplayOrder = 1, ScreenInsets = Enum.ScreenInsets.None }, {
			Content = e(CoinFlights, { targetRef = coinIconRef }),
		}),
		Flash = e(ScreenGui, { DisplayOrder = 2, ScreenInsets = Enum.ScreenInsets.None }, {
			Content = e(ScreenFlash, { flashes = flashes }),
		}),
		Prompts = e(PromptBillboards),
		Rewards = e(RewardBillboards),
		Timers = e(GiftTimers),
	})
end

return App
