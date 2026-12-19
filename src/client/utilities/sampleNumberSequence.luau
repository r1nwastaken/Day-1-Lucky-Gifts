--!strict

-- The value of a number sequence at `time`, from 0 to 1.
const function sampleNumberSequence(sequence: NumberSequence, time: number): number
	const keypoints = sequence.Keypoints

	for index = 2, #keypoints do
		const previous = keypoints[index - 1]
		const current = keypoints[index]

		if time < current.Time then
			const progress = (time - previous.Time) / (current.Time - previous.Time)

			return math.lerp(previous.Value, current.Value, math.max(0, progress))
		end
	end

	return keypoints[#keypoints].Value
end

return sampleNumberSequence
