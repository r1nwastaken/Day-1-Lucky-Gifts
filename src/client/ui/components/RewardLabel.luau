--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Theme = require(script.Parent.Parent.Theme)
const UIComponents = require(script.Parent.ui)
const useAppear = require(script.Parent.Parent.utilities.useAppear)
const useSpring = require(script.Parent.Parent.utilities.useSpring)
const useSway = require(script.Parent.Parent.utilities.useSway)

const Label = UIComponents.Label

const e = React.createElement

const ANIMATION = GiftConfig.RewardAnimation
const GROW_SPRING = ANIMATION.GrowSpring :: useSpring.SpringOptions
const SWING_SPRING = ANIMATION.SwingSpring :: useSpring.SpringOptions

export type Props = {
	title: string,
	color: Color3,
	coins: number,
	isShown: boolean,
	onHidden: () -> (),
}

const function RewardLabel(props: Props)
	const appear = useAppear(props.isShown, GROW_SPRING, props.onHidden)
	const swing = useSpring(ANIMATION.SwingAngle, 0, SWING_SPRING)
	const sway = useSway(ANIMATION.SwayTime)

	return e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = sway:map(function(side: number)
			return UDim2.fromScale(0.5, 0.5 + ANIMATION.SwayHeight * side)
		end),
		Rotation = React.joinBindings({ swing = swing, sway = sway })
			:map(function(values: { swing: number, sway: number })
				return values.swing + ANIMATION.SwayAngle * values.sway
			end),
		Size = UDim2.fromScale(1, 1),
	}, {
		Scale = e("UIScale", {
			Scale = React.joinBindings({ appear = appear, sway = sway })
				:map(function(values: { appear: number, sway: number })
					return math.max(0, values.appear * (1 + ANIMATION.SwayScale * values.sway))
				end),
		}),
		Title = e(Label, {
			Font = Theme.Fonts.Title,
			Size = UDim2.fromScale(1, 0.56),
			Text = `{props.title:upper()}!`,
			TextColor3 = props.color,
		}),
		Coins = e(Label, {
			Position = UDim2.fromScale(0, 0.56),
			Size = UDim2.fromScale(1, 0.44),
			Text = `+{props.coins}`,
		}),
	})
end

return RewardLabel
