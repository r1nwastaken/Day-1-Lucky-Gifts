--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Assets = require(ReplicatedStorage.Shared.Assets)

-- A number stays the same for the whole sound. A NumberSequence changes it from the start (0) to the end (1)
-- of what is played.
export type Curve = number | NumberSequence

export type Sound = {
	id: string,
	-- Seconds of the file to play from and to; without it the whole file plays
	region: NumberRange?,
	-- 0 is silent, 1 is the volume of the file
	volume: Curve,
	-- 1 is the normal speed; faster is also higher in pitch
	playbackSpeed: Curve,
	-- Random change of the speed on every play, so that repeats don't sound the same: 0.05 is up to 5% either way
	speedVariation: number,
	-- Studs, for sounds that play on an object: full volume up to min, silent after max
	minDistance: number,
	maxDistance: number,
}

const MIN_DISTANCE = 15
const MAX_DISTANCE = 80

-- Seconds from the start of the hold
const SHAKE_FADE_START = 4.5
const SHAKE_END = 8.5

-- Full volume until `fadeStart` (0 is the start of the sound, 1 is the end), then down to silence at the end
const function fadeOut(volume: number, fadeStart: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, volume),
		NumberSequenceKeypoint.new(fadeStart, volume),
		NumberSequenceKeypoint.new(1, 0),
	})
end

-- The same file for every rarity until each has its own: the rarer the gift, the higher it plays
const function createJingle(playbackSpeed: number): Sound
	return {
		id = Assets.sounds.jingle_appears,
		volume = 0.7,
		playbackSpeed = playbackSpeed,
		speedVariation = 0,
		minDistance = MIN_DISTANCE,
		maxDistance = MAX_DISTANCE,
	}
end

-- A list with several sounds plays a random one of them. An empty list is silent: its files aren't made yet.
const SoundData = {
	GiftOpen = {
		id = Assets.sounds.gift_open_01,
		volume = 0.8,
		playbackSpeed = NumberSequence.new(0.7, 0.6),
		speedVariation = 0.05,
		minDistance = MIN_DISTANCE,
		maxDistance = MAX_DISTANCE,
	} :: Sound,

	-- One of them plays on every hold
	GiftHold = {
		{
			id = Assets.sounds.gift_prompt_hold_01,
			volume = 0.6,
			playbackSpeed = 1,
			speedVariation = 0.03,
			minDistance = MIN_DISTANCE,
			maxDistance = MAX_DISTANCE,
		},
		{
			id = Assets.sounds.gift_prompt_hold_02,
			region = NumberRange.new(8.5, 12.5),
			volume = fadeOut(0.6, 0.9),
			playbackSpeed = 1,
			speedVariation = 0.03,
			minDistance = MIN_DISTANCE,
			maxDistance = MAX_DISTANCE,
		},
		{
			id = Assets.sounds.gift_prompt_hold_03,
			region = NumberRange.new(0, 3.5),
			volume = fadeOut(0.6, 0.9),
			playbackSpeed = 1,
			speedVariation = 0.03,
			minDistance = MIN_DISTANCE,
			maxDistance = MAX_DISTANCE,
		},
	} :: { Sound },

	-- Plays from the start of the hold to the end of the region, or stops at once if the hold is interrupted
	GiftShake = {
		id = Assets.sounds.gift_shake_01,
		region = NumberRange.new(0, SHAKE_END),
		volume = fadeOut(0.5, SHAKE_FADE_START / SHAKE_END),
		playbackSpeed = 1,
		speedVariation = 0,
		minDistance = MIN_DISTANCE,
		maxDistance = MAX_DISTANCE,
	} :: Sound,

	-- One of them plays on every opening
	LidOpen = {
		{
			id = Assets.sounds.lid_open_01,
			volume = 0.7,
			playbackSpeed = 1,
			speedVariation = 0.05,
			minDistance = MIN_DISTANCE,
			maxDistance = MAX_DISTANCE,
		},
		{
			id = Assets.sounds.lid_open_02,
			volume = 0.7,
			playbackSpeed = 1,
			speedVariation = 0.05,
			minDistance = MIN_DISTANCE,
			maxDistance = MAX_DISTANCE,
		},
	} :: { Sound },

	-- The side ribbons snap
	RibbonTear = {} :: { Sound },

	-- Coins burst out of the gift
	CoinBurst = {} :: { Sound },

	-- One for every rarity, see GiftData
	Jingles = {
		common = createJingle(0.9),
		rare = createJingle(1),
		epic = createJingle(1.1),
		legendary = createJingle(1.2),
	},

	-- The whoosh of the reward label
	LabelAppear = {} :: { Sound },

	-- A flying coin reaches the counter; plays without a position
	CounterTick = {} :: { Sound },

	-- The cooldown of a gift is over
	GiftReady = {} :: { Sound },

	-- One of them plays for the whole firework show, so they are as long as Firework.ShowTime in GiftConfig
	Fireworks = {
		{
			id = Assets.sounds.gift_fireworks_01,
			volume = 0.5,
			playbackSpeed = 1,
			speedVariation = 0,
			minDistance = MIN_DISTANCE,
			maxDistance = MAX_DISTANCE,
		},
		{
			id = Assets.sounds.gift_fireworks_02,
			volume = 0.5,
			playbackSpeed = 1,
			speedVariation = 0,
			minDistance = MIN_DISTANCE,
			maxDistance = MAX_DISTANCE,
		},
	} :: { Sound },
}

return SoundData
