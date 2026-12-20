--!strict

const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

-- Calls `onStep` every frame with the eased progress from 0 to 1. Yields until it is over; cancel the thread to stop.
const function animateValue(
	duration: number,
	style: Enum.EasingStyle,
	direction: Enum.EasingDirection,
	onStep: (progress: number) -> ()
)
	local elapsed = 0

	while elapsed < duration do
		onStep(TweenService:GetValue(elapsed / duration, style, direction))
		elapsed += RunService.PreRender:Wait()
	end

	onStep(1)
end

return animateValue
