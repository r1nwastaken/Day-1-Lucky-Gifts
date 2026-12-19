--!strict

export type LuckyGift = Model & {
	Bow: MeshPart,
	Box: MeshPart,
	BoxInside: MeshPart,
	Lid: MeshPart,
	LidInside: MeshPart,
	RibbonBack: MeshPart,
	RibbonFront: MeshPart,
	RibbonLeft: MeshPart,
	RibbonLid: MeshPart,
	RibbonRight: MeshPart,
	prompt: Part & {
		ProximityPrompt: ProximityPrompt,
	},
}

return {}
