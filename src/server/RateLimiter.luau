--!strict

-- Token bucket: every key has its own bucket, every call takes a token, and the tokens come back over time.
-- Time comes in as an argument, in seconds.

type Bucket = { tokens: number, updatedAt: number }

export type RateLimiter = {
	-- Takes a token; returns false if there is none left
	take: (key: number, now: number) -> boolean,
	remove: (key: number) -> (),
}

-- The capacity is how many calls in a row get through, the refill rate is in tokens per second.
const function create(capacity: number, refillRate: number): RateLimiter
	const buckets: { [number]: Bucket } = {}

	const function take(key: number, now: number): boolean
		const bucket = buckets[key] or { tokens = capacity, updatedAt = now }
		const tokens = math.min(capacity, bucket.tokens + (now - bucket.updatedAt) * refillRate)
		const isAllowed = tokens >= 1

		buckets[key] = { tokens = if isAllowed then tokens - 1 else tokens, updatedAt = now }

		return isAllowed
	end

	const function remove(key: number)
		buckets[key] = nil
	end

	return {
		take = take,
		remove = remove,
	}
end

return { create = create }
