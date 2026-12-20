--!strict

-- Whole seconds as minutes and seconds: 7 is "0:07"
const function formatTime(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return formatTime
