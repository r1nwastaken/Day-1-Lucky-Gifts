--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const EffectImages = require(ReplicatedStorage.Shared.EffectImages)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const createEmitter = require(script.Parent.Parent.utilities.createEmitter)

export type OpeningBurst = {
	play: (rarity: GiftData.Rarity) -> (),
	destroy: () -> (),
}

const CONFIG = GiftConfig.OpeningBurst

-- Coins, confetti, snowflakes and sparkles that fly out of the top of the box.
const function createOpeningBurst(box: BasePart): OpeningBurst
	const attachment = Instance.new("Attachment")
	const confetti: { ParticleEmitter } = {}

	attachment.Position = Vector3.yAxis * box.Size.Y / 2
	attachment.Parent = box

	const coins = createEmitter(attachment, EffectImages.Coin, CONFIG.Coins)
	const glints = {
		createEmitter(attachment, EffectImages.Snowflake, CONFIG.Glints),
		createEmitter(attachment, EffectImages.Sparkle, CONFIG.Glints),
	}

	-- An emitter gives all of its particles the same color
	for _, color in CONFIG.ConfettiColors do
		const emitter = createEmitter(attachment, EffectImages.Confetti, CONFIG.Confetti)

		emitter.Color = ColorSequence.new(color)
		table.insert(confetti, emitter)
	end

	return {
		play = function(rarity: GiftData.Rarity)
			coins:Emit(rarity.coinParticles)

			for _, emitter in confetti do
				emitter:Emit(rarity.confettiParticles // #confetti)
			end

			for _, emitter in glints do
				emitter.Color = ColorSequence.new(rarity.color)
				emitter:Emit(rarity.glintParticles // #glints)
			end
		end,
		destroy = function()
			attachment:Destroy()
		end,
	}
end

return createOpeningBurst
