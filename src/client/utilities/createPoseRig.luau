--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)

type RestPose = {
	part: BasePart,
	cframe: CFrame,
	size: Vector3,
}

export type PoseRig = {
	-- Where the parts are moved from their rest pose, relative to the pivot
	offset: CFrameValue,
	-- How much the parts are stretched away from the pivot along each axis, 1 is the normal size
	stretch: Vector3Value,
	destroy: () -> (),
}

-- Lets a tween move and squash a group of anchored parts as one object: tween `offset` and `stretch` of the rig.
-- Unlike Model:ScaleTo, the stretch can differ per axis.
const function createPoseRig(parts: { BasePart }, pivot: CFrame): PoseRig
	const janitor = Janitor.new()
	const offset = janitor:Add(Instance.new("CFrameValue"), "Destroy")
	const stretch = janitor:Add(Instance.new("Vector3Value"), "Destroy")
	const restPoses: { RestPose } = {}

	stretch.Value = Vector3.one

	for _, part in parts do
		table.insert(restPoses, { part = part, cframe = pivot:ToObjectSpace(part.CFrame), size = part.Size })
	end

	const function applyPose()
		const base = pivot * offset.Value
		const scale = stretch.Value

		for _, rest in restPoses do
			const cframe = rest.cframe

			rest.part.Size = rest.size
				* Vector3.new(
					(cframe.XVector * scale).Magnitude,
					(cframe.YVector * scale).Magnitude,
					(cframe.ZVector * scale).Magnitude
				)
			rest.part.CFrame = base * (cframe.Rotation + cframe.Position * scale)
		end
	end

	janitor:Add(offset.Changed:Connect(applyPose), "Disconnect")
	janitor:Add(stretch.Changed:Connect(applyPose), "Disconnect")

	return {
		offset = offset,
		stretch = stretch,
		destroy = function()
			janitor:Destroy()
		end,
	}
end

return createPoseRig
