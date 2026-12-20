--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const Ripple = require(ReplicatedStorage.Packages.Ripple)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Theme = require(script.Parent.Parent.Theme)

const FLASH = GiftConfig.ScreenFlash

export type Props = {
	-- Flashes each time this number goes up
	flashes: number,
}

-- Covers its parent in white for a moment.
const function ScreenFlash(props: Props)
	const transparency, setTransparency = React.useBinding(1)
	const previousFlashes = React.useRef(props.flashes)
	const tween = React.useMemo(function()
		return Ripple.createTween(1, { duration = FLASH.FadeTime, easing = FLASH.Easing :: any })
	end, {})

	React.useEffect(function()
		const disconnect = tween:onChange(function(value)
			setTransparency(value)
		end)

		tween:start()

		return function()
			disconnect()
			tween:destroy()
		end
	end, {})

	React.useEffect(function()
		if props.flashes > (previousFlashes.current :: number) then
			tween:setPosition(FLASH.StartTransparency)
			tween:setGoal(1)
		end

		previousFlashes.current = props.flashes
	end, { props.flashes })

	return React.createElement("Frame", {
		BackgroundColor3 = Theme.Colors.White,
		BackgroundTransparency = transparency,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	})
end

return ScreenFlash
