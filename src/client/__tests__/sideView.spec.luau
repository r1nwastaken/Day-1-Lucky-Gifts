--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const sideView = require(script.Parent.Parent.utilities.sideView)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PLAYER = Vector3.new(0, 3, 10)
const GIFT = Vector3.new(0, 5, 4)

describe("getViewDirections", function()
	it("is horizontal and at a right angle to the line between the points at 90 degrees", function()
		const side = sideView.getViewDirections(PLAYER, GIFT, Vector3.new(5, 8, 20), { 90 })[1]

		expect(side.Y).toBeCloseTo(0)
		expect(side.Magnitude).toBeCloseTo(1)
		expect(side:Dot(GIFT - PLAYER)).toBeCloseTo(0)
	end)

	it("starts with the side of the viewer, then gives the other one", function()
		const right = sideView.getViewDirections(PLAYER, GIFT, Vector3.new(5, 8, 20), { 90 })
		const left = sideView.getViewDirections(PLAYER, GIFT, Vector3.new(-5, 8, 20), { 90 })

		expect(right[1].X).toBeCloseTo(1)
		expect(right[2].X).toBeCloseTo(-1)
		expect(left[1].X).toBeCloseTo(-1)
	end)

	it("goes behind the first point at smaller angles, in the given order", function()
		const directions = sideView.getViewDirections(PLAYER, GIFT, Vector3.new(5, 8, 20), { 90, 30 })

		expect(#directions).toBe(4)
		expect(directions[3].X).toBeCloseTo(0.5)
		expect(directions[3].Z).toBeCloseTo(math.cos(math.rad(30)))
	end)

	it("faces the viewer when one point is right above the other", function()
		const side = sideView.getViewDirections(Vector3.zero, Vector3.yAxis, Vector3.new(0, 4, 9), { 90 })[1]

		expect(side.Z).toBeCloseTo(1)
	end)

	it("still gives a direction when the viewer is above them too", function()
		const side = sideView.getViewDirections(Vector3.zero, Vector3.yAxis, Vector3.yAxis * 9, { 90 })[1]

		expect(side.Magnitude).toBeCloseTo(1)
	end)
end)

describe("getFitDistance", function()
	it("fits the width exactly", function()
		-- At 90 degrees a square screen shows twice as much as the distance
		expect(sideView.getFitDistance(20, 90, 1)).toBeCloseTo(10)
	end)

	it("is farther on a narrow screen", function()
		expect(sideView.getFitDistance(20, 90, 0.5)).toBeCloseTo(20)
	end)
end)
