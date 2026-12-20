--!strict

const ContentProvider = game:GetService("ContentProvider")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const EffectImages = require(ReplicatedStorage.Shared.EffectImages)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const Types = require(ReplicatedStorage.Shared.Types)
const createEmitter = require(script.Parent.utilities.createEmitter)
const createFirework = require(script.Parent.effects.createFirework)
const createHighlightFlash = require(script.Parent.effects.createHighlightFlash)
const createOpeningBurst = require(script.Parent.effects.createOpeningBurst)
const createTreeStar = require(script.Parent.effects.createTreeStar)
const network = require(script.Parent.network)
const observeCooldown = require(script.Parent.observeCooldown)

const function setupGift(gift: Types.LuckyGift)
	const janitor = Janitor.new()
	const burst = createOpeningBurst(gift.Box)
	const firework = createFirework(gift.Box)
	const highlightFlash = createHighlightFlash(gift.Box)
	const treeStar = createTreeStar(gift.Box)
	const idleSparkles = janitor:Add(createEmitter(gift.Box, EffectImages.Sparkle, GiftConfig.IdleSparkles), "Destroy")

	janitor:Add(burst.destroy, true)
	janitor:Add(firework.destroy, true)
	janitor:Add(highlightFlash.destroy, true)
	janitor:Add(treeStar.destroy, true)

	const function setSparkling(isSparkling: boolean)
		return function()
			idleSparkles.Enabled = isSparkling
		end
	end

	setSparkling(true)()
	janitor:Add(observeCooldown(gift, setSparkling(false), setSparkling(true)), true)

	janitor:Add(
		network.GiftOpened.On(function(opening)
			if opening.gift ~= gift then
				return
			end

			const rarity = GiftData.Rarities[opening.rarity]

			burst.play(rarity)
			janitor:Add(task.spawn(firework.play, rarity.fireworkColors), true, "Firework")

			if rarity.hasHighlight then
				janitor:Add(task.spawn(highlightFlash.play, rarity.color), true, "Highlight")
			end

			if rarity.hasTreeStar then
				janitor:Add(task.spawn(treeStar.play), true, "TreeStar")
			end
		end),
		true
	)

	return function()
		janitor:Destroy()
	end
end

-- Otherwise the first particles can be gone before their image is loaded.
const function preloadImages()
	const textures: { string } = {}

	for _, image in EffectImages :: { [string]: EffectImages.EffectImage } do
		table.insert(textures, image.texture)
	end

	ContentProvider:PreloadAsync(textures)
end

const function start()
	task.spawn(preloadImages)
	Observers.observeTag(GiftConfig.Tag, setupGift, { workspace })
end

return { start = start }
