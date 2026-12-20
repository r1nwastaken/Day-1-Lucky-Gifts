return {
	jestPath = "ReplicatedStorage/DevPackages/Jest",
	placeFile = "build/test.rbxl",
	-- Has loadstring turned on, Jest needs it. The game itself must never have it.
	rojoProject = "test.project.json",
	test = {
		-- Packages come with tests of their own
		testPathIgnorePatterns = { "Packages/_Index" },
	},
}
