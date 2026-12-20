--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)

const EffectImages = require(ReplicatedStorage.Shared.EffectImages)
const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const animateValue = require(script.Parent.Parent.utilities.animateValue)
const createEmitter = require(script.Parent.Parent.utilities.createEmitter)

export type TreeStar = {
	-- Yields until the star and its trail are gone; cancel the thread to stop earlier
	play: () -> (),
	destroy: () -> (),
}

const CONFIG = GiftConfig.TreeStar

-- A star that flies from `origin` to the top of the tree.
const function createTreeStar(origin: BasePart): TreeStar
	const janitor = Janitor.new()

	const function play()
		janitor:Cleanup()

		const target = workspace:FindFirstChild(CONFIG.PartName, true)

		if not target or not target:IsA("BasePart") then
			return
		end

		const start = origin.Position
		const goal = target.Position
		const bend = start + Vector3.yAxis * CONFIG.ArcHeight
		const star = janitor:Add(target:Clone(), "Destroy")

		-- Also renames it, so that another flight doesn't take it for the star of the tree
		star.Name = "FlyingStar"
		star:ClearAllChildren()
		star.Anchored = true
		star.CanCollide = false
		star.CanQuery = false
		star.CanTouch = false

		const trail = createEmitter(star, EffectImages.Sparkle, CONFIG.Trail)

		const function setProgress(progress: number)
			const position = start:Lerp(bend, progress):Lerp(bend:Lerp(goal, progress), progress)
			const spin = CFrame.Angles(0, progress * CONFIG.Spins * 2 * math.pi, 0)

			star.Size = target.Size * math.lerp(CONFIG.StartScale, 1, progress)
			star.CFrame = CFrame.new(position) * target.CFrame.Rotation * spin
		end

		setProgress(0)
		star.Parent = workspace
		trail.Enabled = true
		animateValue(CONFIG.FlyTime, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, setProgress)

		-- The part stays until its last particles fade
		star.Transparency = 1
		trail.Enabled = false
		trail:Emit(CONFIG.ArrivalParticles)
		task.wait(trail.Lifetime.Max)
		janitor:Cleanup()
	end

	return {
		play = play,
		destroy = function()
			janitor:Destroy()
		end,
	}
end

return createTreeStar
