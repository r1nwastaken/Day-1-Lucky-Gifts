--!strict

-- Copies parts into a new model where they are unanchored and welded to `root`, so that physics moves them as one.
-- Only `root` has mass. The copies don't collide.
const function createWeldedCopy(root: BasePart, others: { BasePart }): Model
	const model = Instance.new("Model")

	const function copyPart(part: BasePart): BasePart
		const copy = part:Clone()

		for _, descendant in copy:GetDescendants() do
			-- A copied joint would still hold on to the original parts
			if descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
				descendant:Destroy()
			end
		end

		copy.Anchored = false
		copy.CanCollide = false
		copy.Parent = model

		return copy
	end

	const rootCopy = copyPart(root)
	model.PrimaryPart = rootCopy

	for _, part in others do
		const copy = copyPart(part)
		const weld = Instance.new("WeldConstraint")

		copy.Massless = true
		weld.Part0 = rootCopy
		weld.Part1 = copy
		weld.Parent = copy
	end

	return model
end

return createWeldedCopy
