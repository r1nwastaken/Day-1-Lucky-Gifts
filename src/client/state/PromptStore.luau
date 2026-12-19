--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Charm = require(ReplicatedStorage.Packages.Charm)

-- Triggered lasts from the moment the prompt fires until the key is let go
export type Phase = "Idle" | "Holding" | "Triggered"

export type PromptState = {
	id: number,
	inputType: Enum.ProximityPromptInputType,
	isShown: boolean,
	phase: Phase,
}

export type Prompts = { [ProximityPrompt]: PromptState }

local lastId = 0

const prompts = Charm.atom({} :: Prompts)

const function setPrompt(prompt: ProximityPrompt, state: PromptState?)
	const updated = table.clone(prompts())
	updated[prompt] = state :: any
	prompts(updated)
end

const function show(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType)
	const current = prompts()[prompt]
	local id = if current then current.id else nil

	if not id then
		lastId += 1
		id = lastId
	end

	setPrompt(prompt, { id = id :: number, inputType = inputType, isShown = true, phase = "Idle" })
end

-- Keeps the prompt in the store so that the UI can animate out; the UI calls `remove` when it is done.
const function hide(prompt: ProximityPrompt)
	const current = prompts()[prompt]

	if current then
		setPrompt(prompt, { id = current.id, inputType = current.inputType, isShown = false, phase = "Idle" })
	end
end

const function setPhase(prompt: ProximityPrompt, phase: Phase)
	const current = prompts()[prompt]

	if current and current.isShown then
		setPrompt(prompt, { id = current.id, inputType = current.inputType, isShown = true, phase = phase })
	end
end

const function remove(prompt: ProximityPrompt)
	setPrompt(prompt, nil)
end

return {
	prompts = prompts,
	show = show,
	hide = hide,
	setPhase = setPhase,
	remove = remove,
}
