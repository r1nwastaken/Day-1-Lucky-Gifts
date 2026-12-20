--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

-- Returns the value, but while held it stays what it was before.
const function useHeldValue<T>(value: T, isHeld: boolean): T
	const latest = React.useRef(value)

	if not isHeld then
		latest.current = value
	end

	return latest.current :: T
end

return useHeldValue
