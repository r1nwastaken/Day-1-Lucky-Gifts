--!strict

const SoundData = require(script.Parent.SoundData)

-- Every color between the two
export type ColorRange = { from: Color3, to: Color3 }

export type Rarity = {
	id: string,
	name: string,
	-- Chance in percent; the weights of all rarities add up to 100
	weight: number,
	-- Whole coins, both ends included
	coins: NumberRange,
	color: Color3,
	fireworkColors: ColorRange,
	-- Plays when the reward label appears
	jingle: SoundData.Sound,

	-- Particles that burst out of the gift. Glints are the snowflakes and sparkles in the color of the rarity.
	coinParticles: number,
	confettiParticles: number,
	glintParticles: number,

	-- Extra effects, in the color of the rarity
	hasRays: boolean,
	hasHighlight: boolean,
	hasTreeStar: boolean,
	-- Only for the one who opened the gift
	hasScreenFlash: boolean,
}

-- In the order they are rolled
const RarityList: { Rarity } = {
	{
		id = "common",
		name = "Common",
		weight = 60,
		coins = NumberRange.new(10, 25),
		color = Color3.fromRGB(200, 212, 228),
		fireworkColors = { from = Color3.fromRGB(160, 178, 200), to = Color3.fromRGB(240, 246, 255) },
		jingle = SoundData.Jingles.common,
		coinParticles = 20,
		confettiParticles = 40,
		glintParticles = 16,
		hasRays = false,
		hasHighlight = false,
		hasTreeStar = false,
		hasScreenFlash = false,
	},
	{
		id = "rare",
		name = "Rare",
		weight = 28,
		coins = NumberRange.new(40, 80),
		color = Color3.fromRGB(56, 148, 255),
		fireworkColors = { from = Color3.fromRGB(20, 80, 255), to = Color3.fromRGB(70, 210, 255) },
		jingle = SoundData.Jingles.rare,
		coinParticles = 25,
		confettiParticles = 45,
		glintParticles = 20,
		hasRays = false,
		hasHighlight = false,
		hasTreeStar = false,
		hasScreenFlash = false,
	},
	{
		id = "epic",
		name = "Epic",
		weight = 10,
		coins = NumberRange.new(120, 200),
		color = Color3.fromRGB(176, 72, 255),
		fireworkColors = { from = Color3.fromRGB(120, 30, 255), to = Color3.fromRGB(255, 80, 240) },
		jingle = SoundData.Jingles.epic,
		coinParticles = 32,
		confettiParticles = 50,
		glintParticles = 24,
		hasRays = false,
		hasHighlight = false,
		hasTreeStar = false,
		hasScreenFlash = false,
	},
	{
		id = "legendary",
		name = "Legendary",
		weight = 2,
		coins = NumberRange.new(500, 750),
		color = Color3.fromRGB(255, 184, 28),
		fireworkColors = { from = Color3.fromRGB(255, 70, 0), to = Color3.fromRGB(255, 165, 30) },
		jingle = SoundData.Jingles.legendary,
		coinParticles = 40,
		confettiParticles = 60,
		glintParticles = 30,
		hasRays = true,
		hasHighlight = true,
		hasTreeStar = true,
		hasScreenFlash = true,
	},
}

const Rarities: { [string]: Rarity } = {}

for _, rarity in RarityList do
	Rarities[rarity.id] = rarity
end

return {
	RarityList = RarityList,
	-- The same rarities by id
	Rarities = Rarities,
}
