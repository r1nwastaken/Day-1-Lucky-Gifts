--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const UserInputService = game:GetService("UserInputService")

const React = require(ReplicatedStorage.Packages.React)
const ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

const PromptCard = require(script.Parent.PromptCard)
const PromptStore = require(script.Parent.Parent.Parent.state.PromptStore)
const UIComponents = require(script.Parent.ui)

const Billboard = UIComponents.Billboard

const e = React.createElement

const SIZE = UDim2.fromScale(6, 1.9)

type Props = {
	prompt: ProximityPrompt,
	state: PromptStore.PromptState,
}

const function getKeyText(keyCode: Enum.KeyCode): string
	const text = UserInputService:GetStringForKeyCode(keyCode)

	return if text:match("%S") then text else keyCode.Name
end

const function PromptBillboard(props: Props)
	const prompt = props.prompt
	const state = props.state
	const inputType = state.inputType
	const isTouch = inputType == Enum.ProximityPromptInputType.Touch
	const touchText = if prompt.HoldDuration > 0 then "HOLD" else "TAP"
	const isGamepad = inputType == Enum.ProximityPromptInputType.Gamepad

	const onHidden = React.useCallback(function()
		PromptStore.remove(prompt)
	end, { prompt })

	return e(Billboard, {
		Active = isTouch or prompt.ClickablePrompt,
		Adornee = prompt.Parent,
		AlwaysOnTop = false,
		Size = SIZE,
	}, {
		Card = e(PromptCard, {
			actionText = prompt.ActionText,
			keyText = if isTouch then touchText else getKeyText(prompt.KeyboardKeyCode),
			keyImage = if isGamepad then UserInputService:GetImageForKeyCode(prompt.GamepadKeyCode) else nil,
			isShown = state.isShown,
			isHolding = state.phase == "Holding",
			isPressed = state.phase == "Triggered",
			holdDuration = prompt.HoldDuration,
			onHidden = onHidden,
			onPressBegan = function()
				prompt:InputHoldBegin()
			end,
			onPressEnded = function()
				prompt:InputHoldEnd()
			end,
		}),
	})
end

const function PromptBillboards()
	const prompts = ReactCharm.useAtom(PromptStore.prompts)
	const billboards: { [string]: any } = {}

	for prompt, state in prompts do
		billboards[`Prompt{state.id}`] = e(PromptBillboard, { prompt = prompt, state = state })
	end

	return e(React.Fragment, nil, billboards)
end

return PromptBillboards
