return {
	jestPath = "ReplicatedStorage/DevPackages/Jest",
	placeFile = "build/test.rbxl",
	rojoProject = "dev.project.json",
	test = {
		-- Packages come with tests of their own
		testPathIgnorePatterns = { "Packages/_Index" },
	},
}
