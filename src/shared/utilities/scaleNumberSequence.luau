--!strict

-- The same curve with every value multiplied by `factor`.
const function scaleNumberSequence(sequence: NumberSequence, factor: number): NumberSequence
	const keypoints: { NumberSequenceKeypoint } = {}

	for _, keypoint in sequence.Keypoints do
		table.insert(
			keypoints,
			NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * factor, keypoint.Envelope * factor)
		)
	end

	return NumberSequence.new(keypoints)
end

return scaleNumberSequence
