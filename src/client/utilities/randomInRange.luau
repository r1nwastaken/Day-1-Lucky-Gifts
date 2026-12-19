--!strict

const random = Random.new()

const function randomInRange(range: NumberRange): number
	return random:NextNumber(range.Min, range.Max)
end

return randomInRange
