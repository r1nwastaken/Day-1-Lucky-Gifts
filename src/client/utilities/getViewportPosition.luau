--!strict

const CENTER = Vector2.new(0.5, 0.5)

-- Where a point of the world is on the screen: 0 is the left or the top edge, 1 is the right or the bottom one.
-- A point behind the camera counts as the center.
const function getViewportPosition(camera: Camera, point: Vector3): Vector2
	const position = camera:WorldToViewportPoint(point)

	return if position.Z > 0 then Vector2.new(position.X, position.Y) / camera.ViewportSize else CENTER
end

return getViewportPosition
