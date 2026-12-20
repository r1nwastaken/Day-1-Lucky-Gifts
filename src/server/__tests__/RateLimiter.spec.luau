--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
const RateLimiter = require(script.Parent.Parent.RateLimiter)

const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CAPACITY = 3
-- Tokens per second
const REFILL_RATE = 0.5
const NOW = 1_000
const PLAYER = 1
const OTHER_PLAYER = 2

const function takeMany(limiter: RateLimiter.RateLimiter, count: number, now: number): number
	local allowed = 0

	for _ = 1, count do
		if limiter.take(PLAYER, now) then
			allowed += 1
		end
	end

	return allowed
end

describe("RateLimiter", function()
	it("lets a burst through up to the capacity", function()
		const limiter = RateLimiter.create(CAPACITY, REFILL_RATE)

		expect(takeMany(limiter, CAPACITY, NOW)).toBe(CAPACITY)
	end)

	it("rejects after the burst", function()
		const limiter = RateLimiter.create(CAPACITY, REFILL_RATE)

		expect(takeMany(limiter, CAPACITY + 10, NOW)).toBe(CAPACITY)
		expect(limiter.take(PLAYER, NOW)).toBe(false)
	end)

	it("refills over time", function()
		const limiter = RateLimiter.create(CAPACITY, REFILL_RATE)
		takeMany(limiter, CAPACITY, NOW)

		expect(limiter.take(PLAYER, NOW + 1)).toBe(false)
		expect(limiter.take(PLAYER, NOW + 2)).toBe(true)
		expect(limiter.take(PLAYER, NOW + 2)).toBe(false)
	end)

	it("never refills above the capacity", function()
		const limiter = RateLimiter.create(CAPACITY, REFILL_RATE)
		takeMany(limiter, CAPACITY, NOW)

		expect(takeMany(limiter, CAPACITY + 10, NOW + 1_000)).toBe(CAPACITY)
	end)

	it("gives every player a bucket of their own", function()
		const limiter = RateLimiter.create(CAPACITY, REFILL_RATE)
		takeMany(limiter, CAPACITY, NOW)

		expect(limiter.take(PLAYER, NOW)).toBe(false)
		expect(limiter.take(OTHER_PLAYER, NOW)).toBe(true)
	end)

	it("starts with a full bucket again after it is removed", function()
		const limiter = RateLimiter.create(CAPACITY, REFILL_RATE)
		takeMany(limiter, CAPACITY, NOW)
		limiter.remove(PLAYER)

		expect(takeMany(limiter, CAPACITY + 1, NOW)).toBe(CAPACITY)
	end)
end)
