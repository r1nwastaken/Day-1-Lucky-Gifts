--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Charm = require(ReplicatedStorage.Packages.Charm)

const Types = require(ReplicatedStorage.Shared.Types)

export type Reward = {
	gift: Types.LuckyGift,
	rarity: string,
	coins: number,
}

export type Rewards = { [number]: Reward }

local lastId = 0

const rewards = Charm.atom({} :: Rewards)

-- A gift shows one reward. When two players finish at the same moment, the one who was late sees their own reward
-- first, and the real one replaces it.
const function show(reward: Reward)
	const updated: Rewards = {}

	for id, shown in rewards() do
		if shown.gift ~= reward.gift then
			updated[id] = shown
		end
	end

	lastId += 1
	updated[lastId] = reward
	rewards(updated)
end

const function remove(id: number)
	const updated = table.clone(rewards())
	updated[id] = nil
	rewards(updated)
end

return {
	rewards = rewards,
	show = show,
	remove = remove,
}
