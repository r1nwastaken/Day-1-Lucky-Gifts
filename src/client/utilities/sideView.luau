--!strict

const HORIZONTAL = Vector3.new(1, 0, 1)

const function getHorizontalUnit(vector: Vector3): Vector3?
	const horizontal = vector * HORIZONTAL

	return if horizontal.Magnitude > 1e-3 then horizontal.Unit else nil
end

-- Horizontal directions from which a camera sees both points, the best one first. An angle of 90 is exactly from the
-- side, 0 is from behind `from`. Every angle gives two directions, starting with the side where `viewer` already is.
const function getViewDirections(from: Vector3, to: Vector3, viewer: Vector3, angles: { number }): { Vector3 }
	const toViewer = viewer - from:Lerp(to, 0.5)
	const axis = getHorizontalUnit(to - from)
	-- One point right above the other looks the same from everywhere
	local side = if axis then axis:Cross(Vector3.yAxis) else getHorizontalUnit(toViewer) or Vector3.xAxis
	const behind = if axis then -axis else side:Cross(Vector3.yAxis)

	if side:Dot(toViewer) < 0 then
		side = -side
	end

	const directions: { Vector3 } = {}

	for _, angle in angles do
		const sidePart = side * math.sin(math.rad(angle))
		const behindPart = behind * math.cos(math.rad(angle))

		table.insert(directions, behindPart + sidePart)
		table.insert(directions, behindPart - sidePart)
	end

	return directions
end

-- How far away a camera has to be for `width` studs to fit on the screen. The field of view is vertical, in degrees,
-- and the aspect ratio is the width of the screen divided by its height.
const function getFitDistance(width: number, fieldOfView: number, aspectRatio: number): number
	return width / 2 / (math.tan(math.rad(fieldOfView) / 2) * aspectRatio)
end

return {
	getViewDirections = getViewDirections,
	getFitDistance = getFitDistance,
}
