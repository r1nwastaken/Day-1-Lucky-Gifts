--!strict

const AnimationController = require(script.Parent.Parent.AnimationController)

-- Starts to fade out all parts of the model, doesn't wait for the end.
const function fadeOutModel(playTween: AnimationController.PlayTween, model: Model, time: number)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			playTween(descendant, TweenInfo.new(time), { Transparency = 1 })
		end
	end
end

return fadeOutModel
