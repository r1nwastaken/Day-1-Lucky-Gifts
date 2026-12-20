--!strict

const GiftConfig = {
	-- CollectionService tag of the gift models
	Tag = "Gift",

	-- Seconds the player holds the prompt to open a gift; 0 opens it at once
	HoldDuration = 3,

	-- Seconds until an opened gift can be opened again; keep it longer than the whole LidAnimation
	Cooldown = 10,
	-- Attribute of a gift with the server time of its next opening
	NextOpenAtAttribute = "NextOpenAt",

	-- How often one player can fire the prompts of all gifts together, see RateLimiter
	RateLimit = {
		-- Openings in a row
		Capacity = 5,
		-- Openings per second after that
		RefillRate = 1,
	},

	-- The gift hops from side to side while the prompt is held
	ShakeAnimation = {
		-- Strength of the first hop, the last one has 1
		StartStrength = 0.25,
		-- How the strength and the speed build up over the hold
		BuildUpStyle = Enum.EasingStyle.Quad,

		-- Seconds per hop at the start and at the end of the hold
		StartHopTime = 0.4,
		EndHopTime = 0.18,
		-- Parts of a hop spent going up and coming down, the rest is the squash on the floor
		RisePart = 0.4,
		FallPart = 0.3,

		-- At full strength: studs, then degrees
		HopHeight = 0.9,
		TiltAngle = 14,
		TwistAngle = 10,

		-- At full strength: how much taller the gift gets in the air and how much flatter on the floor
		Stretch = 0.18,
		Squash = 0.28,

		-- Seconds to bounce back after the hold is finished or let go
		SettleTime = 0.8,
	},

	-- The lid with the bow shoots up once the gift opens, falls down next to it, fades out and comes back.
	-- All of it takes 2 * LaunchSpeed / Gravity + RestTime + FadeOutTime + FadeInTime seconds.
	LidAnimation = {
		-- Studs per second: the faster, the higher and the longer it flies
		LaunchSpeed = 70,
		-- How hard the lid is pulled down, for comparison: the normal Roblox gravity is 196.2
		Gravity = 60,
		-- How far from the gift it lands, in studs; the direction is random
		LandingDistance = NumberRange.new(8, 13),
		-- Degrees per second
		SpinSpeed = 400,

		-- Seconds
		RestTime = 5.5,
		FadeOutTime = 0.5,
		FadeInTime = 0.4,
	},

	-- Goes off around the reward label once the gift opens. The colors are in GiftData, a range for every rarity.
	Firework = {
		-- Seconds from the first burst to the last one, and between two bursts
		ShowTime = 4.5,
		BurstInterval = NumberRange.new(0.2, 0.45),

		-- Where a burst can appear, in studs: how far to any side of the label, and how far above or below it
		Distance = NumberRange.new(3, 7),
		HeightOffset = NumberRange.new(-2, 3),

		-- Every burst picks this many random colors from the range
		ColorCount = 4,
		ParticlesPerColor = 8,
		-- A particle flashes in this color, then turns into its own after this part of its lifetime
		StartColor = Color3.new(1, 1, 1),
		FlashPart = 0.15,

		-- Degrees to each side, 180 is all directions
		SpreadAngle = Vector2.new(180, 180),
		-- Studs per second
		Speed = NumberRange.new(25, 35),
		-- How fast the particles slow down
		Drag = 4,
		-- Pulls the particles down
		Acceleration = Vector3.new(0, -10, 0),

		-- Seconds
		Lifetime = NumberRange.new(0.8, 1.4),
		-- Studs, from the start to the end of the lifetime. The drawing fills a third of its image, so 3 looks like 1.
		Size = NumberSequence.new(3, 0),
		-- 1 glows the most, but washes the color out on a bright background
		LightEmission = 0.5,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
	},

	-- The reward label floats up out of the open gift
	RewardAnimation = {
		-- Studs
		Size = Vector2.new(10, 4),
		RiseHeight = 6.5,

		-- Seconds to the top, and a Ripple easing name: "backOut" goes a little too high and drops back
		RiseTime = 1.6,
		RiseEasing = "backOut",
		-- Seconds at the top
		StayTime = 5,

		-- How the label grows on the way up: a lower dampingRatio is bouncier
		GrowSpring = { frequency = 1, dampingRatio = 0.35 },

		-- It comes out tilted by this many degrees and swings until it is straight
		SwingAngle = 22,
		SwingSpring = { frequency = 0.9, dampingRatio = 0.15 },

		-- Gentle movement that never stops: seconds each way, degrees, and parts of the size
		SwayTime = 0.7,
		SwayAngle = 3,
		SwayHeight = 0.05,
		SwayScale = 0.04,
	},

	-- Coins that fly from the gift to the coin counter of the player who opened it
	FlyingCoins = {
		Count = 12,
		-- Openings that can have their coins in the air at once, for the size of the pool
		MaxFlights = 2,

		-- Seconds the first coin flies, and how much later each next one arrives
		FlyTime = 0.9,
		Stagger = 0.05,

		-- Part of the flight in which the coins burst out of the gift, and how far, relative to the screen
		BurstPart = 0.4,
		BurstDistance = NumberRange.new(0.04, 0.14),

		-- Relative to the height of the screen, then how small a coin gets on the way
		Size = 0.07,
		EndScale = 0.7,
		-- Full turns of a coin during the flight
		Spins = 3,
	},

	-- Hangs over a gift
	Timer = {
		-- Studs
		Size = Vector2.new(4.5, 1.2),
		-- Studs above the prompt: over the prompt card when the gift is ready, and under the reward label while it isn't
		ReadyOffset = 2.6,
		CooldownOffset = 0.8,
		MaxDistance = 60,
	},

	PromptAnimation = {
		-- Card size at the end of the hold, 1 is the normal size
		EndScale = 1.5,
		-- How the size builds up over the hold: a Ripple easing name
		Easing = "quadIn",

		-- The shake builds up together with the size
		ShakeAngle = 5,
		ShakesPerSecond = 12,

		-- How the card bounces back after the hold is finished or let go
		ReleaseSpring = { frequency = 2.5, dampingRatio = 0.35 },

		-- How much the card shrinks once the prompt fires, until the key is let go
		PressSquash = 0.08,

		Sparkles = {
			-- Particles per second, builds up together with the size of the card
			StartRate = 30,
			EndRate = 150,

			-- Relative to the height of the card
			Size = 0.55,
			Speed = NumberRange.new(1.5, 3),

			-- Seconds
			Lifetime = NumberRange.new(0.5, 1),
			-- Seconds until a particle loses half of its speed
			Drag = 0.4,
			-- Degrees per second
			RotSpeed = NumberRange.new(-180, 180),
		},
	},
}

return GiftConfig
