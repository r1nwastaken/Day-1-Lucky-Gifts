--!strict

export type Signal<T> = {
	fire: (value: T) -> (),
	-- Returns a function that disconnects the callback
	connect: (callback: (value: T) -> ()) -> () -> (),
}

-- Callbacks run in threads of their own, so one that yields or fails doesn't hold up the others.
const function createSignal<T>(): Signal<T>
	const callbacks: { [{}]: (value: T) -> () } = {}

	return {
		fire = function(value: T)
			for _, callback in table.clone(callbacks) do
				task.spawn(callback, value)
			end
		end,
		connect = function(callback: (value: T) -> ())
			const key = {}
			callbacks[key] = callback

			return function()
				callbacks[key] = nil
			end
		end,
	}
end

return createSignal
