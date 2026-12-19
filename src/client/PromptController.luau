--!strict

const ProximityPromptService = game:GetService("ProximityPromptService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)

const PromptStore = require(script.Parent.state.PromptStore)

const function start()
	const janitor = Janitor.new()

	const function hide(prompt: ProximityPrompt)
		janitor:Remove(prompt)
		PromptStore.hide(prompt)
	end

	janitor:Add(
		ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
			if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
				return
			end

			PromptStore.show(prompt, inputType)

			-- PromptHidden isn't guaranteed to fire for a destroyed prompt
			janitor:Add(
				prompt.Destroying:Connect(function()
					hide(prompt)
				end),
				"Disconnect",
				prompt
			)
		end),
		"Disconnect"
	)

	janitor:Add(ProximityPromptService.PromptHidden:Connect(hide), "Disconnect")

	const function setPhaseOn(signal: RBXScriptSignal, phase: PromptStore.Phase)
		janitor:Add(
			signal:Connect(function(prompt: ProximityPrompt)
				PromptStore.setPhase(prompt, phase)
			end),
			"Disconnect"
		)
	end

	setPhaseOn(ProximityPromptService.PromptButtonHoldBegan, "Holding")
	setPhaseOn(ProximityPromptService.PromptButtonHoldEnded, "Idle")
	setPhaseOn(ProximityPromptService.PromptTriggered, "Triggered")
	setPhaseOn(ProximityPromptService.PromptTriggerEnded, "Idle")

	return janitor
end

return { start = start }
