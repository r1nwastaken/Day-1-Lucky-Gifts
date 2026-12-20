--!strict

export type Pool<T> = {
	items: { T },
	-- Returns nil if all items are in use
	take: () -> T?,
	release: (item: T) -> (),
}

-- A fixed number of items that are reused instead of being created and destroyed.
const function createPool<T>(size: number, createItem: () -> T): Pool<T>
	const items: { T } = {}

	for _ = 1, size do
		table.insert(items, createItem())
	end

	const free = table.clone(items)

	return {
		items = items,
		take = function()
			return table.remove(free)
		end,
		release = function(item: T)
			table.insert(free, item)
		end,
	}
end

return createPool
