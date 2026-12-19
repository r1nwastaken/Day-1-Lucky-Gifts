--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const PromptBillboards = require(script.Parent.Parent.components.PromptBillboards)
const RewardBillboards = require(script.Parent.Parent.components.RewardBillboards)
const UIComponents = require(script.Parent.Parent.components.ui)

const ScreenGui = UIComponents.ScreenGui

const e = React.createElement

const function App()
	return e(React.Fragment, nil, {
		Hud = e(ScreenGui, {}),
		Prompts = e(PromptBillboards),
		Rewards = e(RewardBillboards),
	})
end

return App
