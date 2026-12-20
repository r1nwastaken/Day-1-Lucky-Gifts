--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const animateValue = require(script.Parent.Parent.utilities.animateValue)

export type HighlightFlash = {
	-- Yields until the outline is gone; cancel the thread to stop earlier
	play: (color: Color3) -> (),
	destroy: () -> (),
}

-- An outline around the part that lights up and fades.
const function createHighlightFlash(part: BasePart): HighlightFlash
	const highlight = Instance.new("Highlight")

	highlight.Adornee = part
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Enabled = false
	highlight.FillTransparency = 1
	highlight.Parent = part

	return {
		play = function(color: Color3)
			highlight.OutlineColor = color
			highlight.Enabled = true

			animateValue(
				GiftConfig.Highlight.FadeTime,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In,
				function(progress)
					highlight.OutlineTransparency = progress
				end
			)
			highlight.Enabled = false
		end,
		destroy = function()
			highlight:Destroy()
		end,
	}
end

return createHighlightFlash
