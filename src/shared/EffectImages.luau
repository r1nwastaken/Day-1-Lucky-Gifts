--!strict

const Assets = require(script.Parent.Assets)

export type EffectImage = {
	texture: string,
	-- How much bigger the whole image is than the drawing in it. Sizes of the effects are sizes of the drawing.
	scale: number,
}

const FIREWORK: EffectImage = { texture = Assets.images["firework lucky gift"], scale = 3 }
const SPARKLE: EffectImage = { texture = Assets.images["sparkle lucky gift ui"], scale = 1.6 }
const STAR: EffectImage = { texture = Assets.images["lucky gift ready state"], scale = 0 }

return {
	Coin = { texture = Assets.images.coin, scale = 1 } :: EffectImage,
	Firework = FIREWORK,
	Sparkle = SPARKLE,

	-- These have no drawing of their own yet and borrow one
	Confetti = SPARKLE,
	Rays = STAR,
	Snowflake = FIREWORK,
}
