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

const function setReward(id: number, reward: Reward?)
	const updated = table.clone(rewards())
	updated[id] = reward :: any
	rewards(updated)
end

const function show(reward: Reward)
	lastId += 1
	setReward(lastId, reward)
end

const function remove(id: number)
	setReward(id, nil)
end

return {
	rewards = rewards,
	show = show,
	remove = remove,
}
