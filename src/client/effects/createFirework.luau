--!strict

const ContentProvider = game:GetService("ContentProvider")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Assets = require(ReplicatedStorage.Shared.Assets)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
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
const TEXTURE = Assets.images["firework lucky gift"]

const random = Random.new()

const function createEmitter(parent: Attachment): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")

	emitter.Acceleration = CONFIG.Acceleration
	emitter.Drag = CONFIG.Drag
	emitter.Enabled = false
	emitter.Lifetime = CONFIG.Lifetime
	emitter.LightEmission = CONFIG.LightEmission
	emitter.Orientation = CONFIG.Orientation
	emitter.Size = CONFIG.Size
	emitter.Speed = CONFIG.Speed
	emitter.SpreadAngle = CONFIG.SpreadAngle
	emitter.Texture = TEXTURE
	emitter.Parent = parent

	return emitter
end

-- An emitter gives all of its particles the same color, so a burst is split between several of them.
const function createBurst(parent: BasePart): Burst
	const attachment = Instance.new("Attachment")
	const emitters: { ParticleEmitter } = {}

	attachment.Parent = parent

	for _ = 1, CONFIG.ColorCount do
		table.insert(emitters, createEmitter(attachment))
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

	-- Otherwise the first burst can be over before its texture is loaded
	task.spawn(function()
		ContentProvider:PreloadAsync({ bursts[1].emitters[1] :: Instance })
	end)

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
