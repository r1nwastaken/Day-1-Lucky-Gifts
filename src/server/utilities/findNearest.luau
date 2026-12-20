--!strict

-- The item closest to the position, or nil if there are no items.
const function findNearest<T>(items: { T }, position: Vector3, getPosition: (item: T) -> Vector3): T?
	local nearest: T? = nil
	local nearestDistance = math.huge

	for _, item in items do
		const distance = (getPosition(item) - position).Magnitude

		if distance < nearestDistance then
			nearest = item
			nearestDistance = distance
		end
	end

	return nearest
end

return findNearest
