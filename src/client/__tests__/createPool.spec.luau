--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const createPool = require(script.Parent.Parent.utilities.createPool)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const function createItem(): { number }
	return {}
end

describe("createPool", function()
	it("gives each item once, then nothing", function()
		const pool = createPool(2, createItem)
		const first = pool.take()
		const second = pool.take()

		expect(first).never.toBe(second)
		expect(pool.take()).toBeNil()
	end)

	it("gives a released item again", function()
		const pool = createPool(1, createItem)
		const item = pool.take() :: { number }

		pool.release(item)

		expect(pool.take()).toBe(item)
	end)
end)
