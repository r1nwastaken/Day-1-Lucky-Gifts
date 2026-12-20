--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const EffectImages = require(ReplicatedStorage.Shared.EffectImages)
const scaleNumberSequence = require(ReplicatedStorage.Shared.utilities.scaleNumberSequence)

-- Creates an emitter that is off: turn it on, or call Emit. `Size` in the properties is the size of the drawing.
const function createEmitter(
	parent: Instance,
	image: EffectImages.EffectImage,
	properties: { [string]: any }
): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")

	emitter.Enabled = false

	for name, value in properties do
		(emitter :: any)[name] = value
	end

	emitter.Size = scaleNumberSequence(emitter.Size, image.scale)
	emitter.Texture = image.texture
	emitter.Parent = parent

	return emitter
end

return createEmitter
