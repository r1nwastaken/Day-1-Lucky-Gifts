--!strict

-- Every color between the two
export type ColorRange = { from: Color3, to: Color3 }

export type Rarity = {
	name: string,
	color: Color3,
	fireworkColors: ColorRange,
}

const Rarities: { [string]: Rarity } = {
	common = {
		name = "Common",
		color = Color3.fromRGB(200, 212, 228),
		fireworkColors = { from = Color3.fromRGB(200, 212, 228), to = Color3.fromRGB(200, 212, 228) },
	},
	rare = {
		name = "Rare",
		color = Color3.fromRGB(56, 148, 255),
		fireworkColors = { from = Color3.fromRGB(56, 148, 255), to = Color3.fromRGB(56, 148, 255) },
	},
	epic = {
		name = "Epic",
		color = Color3.fromRGB(176, 72, 255),
		fireworkColors = { from = Color3.fromRGB(176, 72, 255), to = Color3.fromRGB(176, 72, 255) },
	},
	legendary = {
		name = "Legendary",
		color = Color3.fromRGB(255, 184, 28),
		fireworkColors = { from = Color3.fromRGB(255, 70, 0), to = Color3.fromRGB(255, 165, 30) },
	},
}

return {
	Rarities = Rarities,
}
