--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const EffectImages = require(ReplicatedStorage.Shared.EffectImages)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const createEmitter = require(script.Parent.Parent.utilities.createEmitter)
const randomInRange = require(script.Parent.Parent.utilities.randomInRange)

type Burst = {
	attachment: Attachment,
	emitters: { ParticleEmitter },
}

export type Firework = {
	-- Yields until the last burst; cancel the thread to stop earlier
	play: (colors: GiftData.ColorRange) -> (),
	destroy: () -> (),
}

const CONFIG = GiftConfig.Firework
const LABEL_HEIGHT = GiftConfig.RewardAnimation.RiseHeight
-- Changing the color of an emitter recolors its living particles, so a burst is reused only after they are gone
const POOL_SIZE = math.ceil(CONFIG.Lifetime.Max / CONFIG.BurstInterval.Min) + 1

const PARTICLES = {
	Acceleration = CONFIG.Acceleration,
	Drag = CONFIG.Drag,
	Lifetime = CONFIG.Lifetime,
	LightEmission = CONFIG.LightEmission,
	Orientation = CONFIG.Orientation,
	Size = CONFIG.Size,
	Speed = CONFIG.Speed,
	SpreadAngle = CONFIG.SpreadAngle,
}

const random = Random.new()

-- An emitter gives all of its particles the same color, so a burst is split between several of them.
const function createBurst(parent: BasePart): Burst
	const attachment = Instance.new("Attachment")
	const emitters: { ParticleEmitter } = {}

	attachment.Parent = parent

	for _ = 1, CONFIG.ColorCount do
		table.insert(emitters, createEmitter(attachment, EffectImages.Firework, PARTICLES))
	end

	return { attachment = attachment, emitters = emitters }
end

const function emit(burst: Burst, colors: GiftData.ColorRange)
	const side = CFrame.Angles(0, random:NextNumber(0, 2 * math.pi), 0).LookVector
	const height = LABEL_HEIGHT + randomInRange(CONFIG.HeightOffset)

	burst.attachment.Position = side * randomInRange(CONFIG.Distance) + Vector3.yAxis * height

	for _, emitter in burst.emitters do
		const color = colors.from:Lerp(colors.to, random:NextNumber())

		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, CONFIG.StartColor),
			ColorSequenceKeypoint.new(CONFIG.FlashPart, color),
			ColorSequenceKeypoint.new(1, color),
		})
		emitter:Emit(CONFIG.ParticlesPerColor)
	end
end

const function createFirework(parent: BasePart): Firework
	const bursts: { Burst } = {}
	local nextBurst = 1

	for _ = 1, POOL_SIZE do
		table.insert(bursts, createBurst(parent))
	end

	const function play(colors: GiftData.ColorRange)
		const endsAt = os.clock() + CONFIG.ShowTime

		while os.clock() < endsAt do
			emit(bursts[nextBurst], colors)
			nextBurst = nextBurst % POOL_SIZE + 1
			task.wait(randomInRange(CONFIG.BurstInterval))
		end
	end

	return {
		play = play,
		destroy = function()
			for _, burst in bursts do
				burst.attachment:Destroy()
			end
		end,
	}
end

return createFirework
