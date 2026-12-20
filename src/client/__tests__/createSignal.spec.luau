--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const createSignal = require(script.Parent.Parent.utilities.createSignal)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

describe("createSignal", function()
	it("calls every callback with the value", function()
		const signal = createSignal() :: createSignal.Signal<number>
		local first = 0
		local second = 0

		signal.connect(function(value)
			first += value
		end)
		signal.connect(function(value)
			second += value
		end)
		signal.fire(5)

		expect(first).toBe(5)
		expect(second).toBe(5)
	end)

	it("doesn't call a disconnected callback", function()
		const signal = createSignal() :: createSignal.Signal<number>
		local calls = 0

		const disconnect = signal.connect(function()
			calls += 1
		end)

		signal.fire(1)
		disconnect()
		signal.fire(1)

		expect(calls).toBe(1)
	end)
end)
