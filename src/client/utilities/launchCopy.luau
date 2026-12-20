--!strict

-- Makes the part fall with its own gravity instead of the one of the workspace.
const function setGravity(part: BasePart, gravity: number)
	const attachment = Instance.new("Attachment")
	const force = Instance.new("VectorForce")

	attachment.Parent = part
	force.ApplyAtCenterOfMass = true
	force.Attachment0 = attachment
	force.Force = Vector3.yAxis * part.Mass * (workspace.Gravity - gravity)
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.Parent = part
end

-- Throws a copy of a model made by createWeldedCopy. Velocities are in studs and radians per second.
const function launchCopy(template: Model, gravity: number, velocity: Vector3, angularVelocity: Vector3): Model
	const copy = template:Clone()
	const root = copy.PrimaryPart :: BasePart

	setGravity(root, gravity)
	copy.Parent = workspace
	root.AssemblyLinearVelocity = velocity
	root.AssemblyAngularVelocity = angularVelocity

	return copy
end

return launchCopy
