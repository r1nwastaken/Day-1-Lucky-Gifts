--!strict

-- Properties of a ParticleEmitter. Size is the size of the drawing in studs, see EffectImages.
type Particles = { [string]: any }

-- Fully visible, then fades out
const FADE_OUT = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.6, 0),
	NumberSequenceKeypoint.new(1, 1),
})

-- Grows from nothing and shrinks back
const function growAndShrink(size: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, size),
		NumberSequenceKeypoint.new(1, 0),
	})
end

const GiftConfig = {
	-- CollectionService tag of the gift models
	Tag = "Gift",

	-- Seconds the player holds the prompt to open a gift; 0 opens it at once
	HoldDuration = 3,

	-- Seconds until an opened gift can be opened again; keep it longer than the whole LidAnimation
	Cooldown = 10,
	-- Attribute of a gift with the server time of its next opening
	NextOpenAtAttribute = "NextOpenAt",

	-- How often one player can fire the prompts of all gifts together, see RateLimiter.
	-- Starting a hold has the same limit, counted apart.
	RateLimit = {
		-- Openings in a row
		Capacity = 5,
		-- Openings per second after that
		RefillRate = 1,
	},

	-- The gift floats up and down while nobody opens it
	IdleAnimation = {
		-- Studs
		BobHeight = 0.25,
		-- Seconds up and down again
		Period = 2,
	},

	-- Come off a gift that is ready to open
	IdleSparkles = {
		Color = ColorSequence.new(Color3.fromRGB(255, 244, 190)),
		Lifetime = NumberRange.new(0.8, 1.4),
		LightEmission = 1,
		LightInfluence = 0,
		-- Per second
		Rate = 2.5,
		Rotation = NumberRange.new(-45, 45),
		RotSpeed = NumberRange.new(-60, 60),
		Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = growAndShrink(0.6),
		Speed = NumberRange.new(0.5, 1.5),
		Transparency = FADE_OUT,
	} :: Particles,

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

	-- The camera glides to the side of the player and the gift while the prompt is held, and back when it ends
	HoldCamera = {
		-- Degrees; a narrow one looks more like a film
		FieldOfView = 45,
		-- Studs from the focus at the end of the hold; farther if the player and the gift don't fit on the screen
		Distance = 11,
		-- How much farther the camera starts, it slowly moves in during the hold
		StartScale = 1.3,
		-- Degrees around the player and the gift: 90 is exactly from the side, 0 is from behind the player.
		-- The camera takes the first one that it can reach without going through anything.
		Angles = { 90, 75, 60, 45, 30 },
		-- Degrees above the horizon
		Elevation = 8,
		-- What the camera looks at: 0 is the player, 1 is the gift
		GiftFocus = 0.55,
		-- Studs that stay free on the screen next to the player and the gift
		Margin = 3.5,
		-- Studs that stay free around the camera
		CameraRadius = 1,

		-- Going to the side, going back after the hold, and moving in: a higher frequency is faster.
		-- No overshoot with a dampingRatio of 1.
		BlendSpring = { frequency = 0.55, dampingRatio = 1 },
		ReturnSpring = { frequency = 1.1, dampingRatio = 1 },
		PushSpring = { frequency = 0.3, dampingRatio = 1 },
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

	-- The side ribbons snap once the gift opens, fly apart and come back together with the lid
	RibbonAnimation = {
		-- Studs per second, away from the box and up
		SideSpeed = NumberRange.new(14, 22),
		UpSpeed = NumberRange.new(16, 24),
		-- How hard the ribbons are pulled down, see LidAnimation
		Gravity = 60,
		-- Degrees per second
		SpinSpeed = 900,

		-- Seconds in the air before they fade, so that they are gone by the time they reach the floor
		FlyTime = 0.5,
		FadeOutTime = 0.3,
	},

	-- Bursts out of the gift once it opens. How many particles there are is in GiftData.
	OpeningBurst = {
		Coins = {
			Acceleration = Vector3.new(0, -50, 0),
			Drag = 1,
			Lifetime = NumberRange.new(0.6, 1),
			LightInfluence = 0,
			Rotation = NumberRange.new(-180, 180),
			RotSpeed = NumberRange.new(-200, 200),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.9),
				NumberSequenceKeypoint.new(0.6, 0.9),
				NumberSequenceKeypoint.new(1, 0.3),
			}),
			Speed = NumberRange.new(18, 30),
			SpreadAngle = Vector2.new(35, 35),
			Transparency = FADE_OUT,
		} :: Particles,

		Confetti = {
			Acceleration = Vector3.new(0, -12, 0),
			Drag = 3,
			Lifetime = NumberRange.new(1.5, 2.5),
			LightInfluence = 0,
			Rotation = NumberRange.new(-180, 180),
			RotSpeed = NumberRange.new(-400, 400),
			Size = NumberSequence.new(0.5),
			Speed = NumberRange.new(15, 25),
			SpreadAngle = Vector2.new(60, 60),
			Transparency = FADE_OUT,
		} :: Particles,
		-- The confetti is split evenly between them
		ConfettiColors = {
			Color3.fromRGB(240, 48, 72),
			Color3.fromRGB(46, 204, 113),
			Color3.fromRGB(255, 200, 40),
			Color3.fromRGB(245, 250, 255),
			Color3.fromRGB(56, 148, 255),
		},

		-- Snowflakes and sparkles, half of the particles each
		Glints = {
			Lifetime = NumberRange.new(0.3, 0.6),
			LightEmission = 1,
			LightInfluence = 0,
			Rotation = NumberRange.new(-180, 180),
			RotSpeed = NumberRange.new(-90, 90),
			Size = growAndShrink(1),
			Speed = NumberRange.new(6, 12),
			SpreadAngle = Vector2.new(180, 180),
			Transparency = FADE_OUT,
		} :: Particles,
	},

	-- Turn behind the gift for as long as the reward label is shown
	Rays = {
		-- Studs across, and how far behind the gift
		Size = 14,
		Distance = 3,
		-- Degrees per second
		SpinSpeed = 30,
		Transparency = 0.3,
	},

	-- Outline of the open box
	Highlight = {
		-- Seconds
		FadeTime = 0.6,
	},

	ScreenFlash = {
		StartTransparency = 0.5,
		-- Seconds, and a Ripple easing name
		FadeTime = 0.25,
		Easing = "quadOut",
	},

	-- A copy of the star of the tree flies out of the gift to its place on the treetop
	TreeStar = {
		-- Name of the part in the workspace; without it there is no star
		PartName = "FestiveTreeStar",
		-- Seconds
		FlyTime = 1.2,
		-- Studs the path bends up over the gift
		ArcHeight = 18,
		-- Size at the start, 1 is the size of the star on the tree
		StartScale = 0.25,
		-- Full turns on the way
		Spins = 3,

		Trail = {
			Color = ColorSequence.new(Color3.fromRGB(255, 200, 50)),
			Lifetime = NumberRange.new(0.4, 0.8),
			LightEmission = 1,
			LightInfluence = 0,
			Rate = 60,
			Rotation = NumberRange.new(-180, 180),
			Size = growAndShrink(1),
			Speed = NumberRange.new(1, 4),
			SpreadAngle = Vector2.new(180, 180),
			Transparency = FADE_OUT,
		} :: Particles,
		-- Particles that burst off the treetop
		ArrivalParticles = 25,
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
		-- Studs, from the start to the end of the lifetime
		Size = NumberSequence.new(1, 0),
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
