--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const GiftData = require(ReplicatedStorage.Shared.GiftData)
const Types = require(ReplicatedStorage.Shared.Types)
const createFirework = require(script.Parent.effects.createFirework)
const network = require(script.Parent.network)

const function setupGift(gift: Types.LuckyGift)
	const janitor = Janitor.new()
	const firework = createFirework(gift.Box)

	janitor:Add(firework.destroy, true)
	janitor:Add(
		network.GiftOpened.On(function(opening)
			if opening.gift == gift then
				const colors = GiftData.Rarities[opening.rarity].fireworkColors

				janitor:Add(task.spawn(firework.play, colors), true, "Firework")
			end
		end),
		true
	)

	return function()
		janitor:Destroy()
	end
end

const function start()
	Observers.observeTag(GiftConfig.Tag, setupGift, { workspace })
end

return { start = start }
