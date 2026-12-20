--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")
const SoundService = game:GetService("SoundService")

const SoundData = require(ReplicatedStorage.Shared.SoundData)
const sampleNumberSequence = require(script.Parent.utilities.sampleNumberSequence)

-- Anything left out is taken from the sound data.
export type Options = {
	-- A part or an attachment the sound comes from; without it the sound has no position
	parent: Instance?,
	region: NumberRange?,
	volume: SoundData.Curve?,
	playbackSpeed: SoundData.Curve?,
	speedVariation: number?,
	minDistance: number?,
	maxDistance: number?,
}

-- Seconds a sound may take to load. One that never loads never ends, so it would stay in memory.
const LOAD_TIMEOUT = 10
-- A sound that slows down to 0 would never end either
const MIN_SPEED = 0.05

const random = Random.new()

const function sample(curve: SoundData.Curve, progress: number): number
	return if typeof(curve) == "number" then curve else sampleNumberSequence(curve, progress)
end

-- Plays a sound once and destroys it when it ends. Destroy the returned Sound to cut it short.
const function play(data: SoundData.Sound, options: Options?): Sound
	const overrides: Options = options or {}
	const region = overrides.region or data.region
	const volume = overrides.volume or data.volume
	const speed = overrides.playbackSpeed or data.playbackSpeed
	const variation = overrides.speedVariation or data.speedVariation
	const speedFactor = 1 + random:NextNumber(-variation, variation)

	const sound = Instance.new("Sound")
	sound.SoundId = data.id
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = overrides.minDistance or data.minDistance
	sound.RollOffMaxDistance = overrides.maxDistance or data.maxDistance

	const function destroy()
		sound:Destroy()
	end

	const function update()
		const startTime = if region then region.Min else 0
		const endTime = if region then region.Max else sound.TimeLength
		const progress = if endTime > startTime then (sound.TimePosition - startTime) / (endTime - startTime) else 0

		if region and progress >= 1 then
			destroy()
			return
		end

		sound.Volume = sample(volume, progress)
		sound.PlaybackSpeed = math.max(MIN_SPEED, sample(speed, progress) * speedFactor)
	end

	if region then
		sound.TimePosition = region.Min
	end

	update()

	const connection = RunService.Heartbeat:Connect(update)

	sound.Destroying:Once(function()
		connection:Disconnect()
	end)
	sound.Ended:Once(destroy)
	sound.Stopped:Once(destroy)

	task.delay(LOAD_TIMEOUT, function()
		if not sound.IsLoaded then
			destroy()
		end
	end)

	sound.Parent = overrides.parent or SoundService
	sound:Play()

	return sound
end

-- Plays one of the sounds, picked at random. Returns nil if there are none.
const function playRandom(variants: { SoundData.Sound }, options: Options?): Sound?
	if #variants == 0 then
		return nil
	end

	return play(variants[random:NextInteger(1, #variants)], options)
end

return {
	play = play,
	playRandom = playRandom,
}
