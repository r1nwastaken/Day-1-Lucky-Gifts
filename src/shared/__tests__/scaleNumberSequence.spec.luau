--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const scaleNumberSequence = require(ReplicatedStorage.Shared.utilities.scaleNumberSequence)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("scaleNumberSequence", function()
	it("scales the values and keeps the times", function()
		const scaled = scaleNumberSequence(
			NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 2, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
			3
		)
		const middle = scaled.Keypoints[2]

		expect(#scaled.Keypoints).toBe(3)
		expect(scaled.Keypoints[1].Value).toBe(3)
		expect(middle.Time).toBe(0.25)
		expect(middle.Value).toBe(6)
		expect(middle.Envelope).toBe(3)
		expect(scaled.Keypoints[3].Value).toBe(0)
	end)
end)
