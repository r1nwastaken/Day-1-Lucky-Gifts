--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const PromptSparkles = require(script.Parent.PromptSparkles)
const Theme = require(script.Parent.Parent.Theme)
const UIComponents = require(script.Parent.ui)
const useAppear = require(script.Parent.Parent.utilities.useAppear)
const useHold = require(script.Parent.Parent.utilities.useHold)
const useSpring = require(script.Parent.Parent.utilities.useSpring)

const Label = UIComponents.Label
const Panel = UIComponents.Panel
const ProgressFill = UIComponents.ProgressFill

const e = React.createElement

const CARD_DEPTH = 0.1
const KEY_DEPTH = 0.16
const ANIMATION = GiftConfig.PromptAnimation
const RELEASE_SPRING = ANIMATION.ReleaseSpring :: useSpring.SpringOptions

export type Props = {
	actionText: string,
	keyText: string?,
	keyImage: string?,
	isShown: boolean,
	isHolding: boolean,
	isPressed: boolean,
	holdDuration: number,
	onHidden: () -> (),
	onPressBegan: (() -> ())?,
	onPressEnded: (() -> ())?,
}

const function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

-- InputEnded of the card isn't enough: the camera moves during the hold, so the card can slide away from the finger.
const function onRelease(input: InputObject, callback: () -> ())
	local connection: RBXScriptConnection

	connection = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
		const state = input.UserInputState

		if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			connection:Disconnect()
			callback()
		end
	end)
end

const function PromptCard(props: Props)
	const appear = useAppear(props.isShown, Theme.Springs.Enter, props.onHidden)
	const hold = useHold(props.isHolding, props.holdDuration, ANIMATION.Easing, RELEASE_SPRING)
	const progress = useHold(props.isHolding, props.holdDuration, "linear", Theme.Springs.Exit)
	const squash = useSpring(0, if props.isPressed then 1 else 0, Theme.Springs.Press)
	const press = useSpring(0, if props.isHolding or props.isPressed then 1 else 0, Theme.Springs.Press)

	const button = e("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Rotation = hold:map(function(strength: number)
			return ANIMATION.ShakeAngle * strength * math.sin(os.clock() * ANIMATION.ShakesPerSecond * 2 * math.pi)
		end),
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		ZIndex = 2,

		[React.Event.InputBegan] = function(_, input: InputObject)
			if not isPress(input) or input.UserInputState ~= Enum.UserInputState.Begin then
				return
			end

			if props.onPressBegan then
				props.onPressBegan()
			end

			if props.onPressEnded then
				onRelease(input, props.onPressEnded)
			end
		end,
	}, {
		Scale = e("UIScale", {
			Scale = React.joinBindings({ appear = appear, hold = hold, squash = squash })
				:map(function(values: { appear: number, hold: number, squash: number })
					const growth = 1 + (ANIMATION.EndScale - 1) * values.hold
					const squashed = 1 - ANIMATION.PressSquash * values.squash

					return math.max(0, values.appear * growth * squashed)
				end),
		}),
		Card = e(Panel, { color = Theme.Colors.Red, depth = CARD_DEPTH }, {
			Progress = e(ProgressFill, { color = Theme.Colors.Gold, progress = progress }),
			Key = e("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.06, 0.5),
				Size = UDim2.fromScale(0.7, 0.7),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ZIndex = 2,
			}, {
				Keycap = e(Panel, { color = Theme.Colors.Snow, depth = KEY_DEPTH, press = press }, {
					Icon = if props.keyImage
						then e("ImageLabel", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							Image = props.keyImage,
							Position = UDim2.fromScale(0.5, 0.5),
							ScaleType = Enum.ScaleType.Fit,
							Size = UDim2.fromScale(0.8, 0.8),
						})
						else e(Label, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.8, 0.8),
							Text = props.keyText or "",
							TextColor3 = Theme.Colors.Red,
						}),
				}),
			}),
			Action = e(Label, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(0.94, 0.5),
				Size = UDim2.fromScale(0.58, 0.64),
				Text = props.actionText,
				ZIndex = 2,
			}),
		}),
	})

	return e(React.Fragment, nil, {
		Sparkles = e(PromptSparkles, { isEmitting = props.isHolding, strength = hold }),
		Button = button,
	})
end

return PromptCard
