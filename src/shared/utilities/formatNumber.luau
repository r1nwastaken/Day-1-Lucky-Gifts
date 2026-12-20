--!strict

-- 1234567 -> "1,234,567"
const function formatNumber(value: number): string
	const digits = string.format("%d", math.abs(value))
	const grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")

	return if value < 0 then `-{grouped}` else grouped
end

return formatNumber
