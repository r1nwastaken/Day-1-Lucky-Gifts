--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Janitor = require(ReplicatedStorage.Packages.Janitor)
const Observers = require(ReplicatedStorage.Packages.Observers)

const GiftConfig = require(ReplicatedStorage.Shared.GiftConfig)
const Types = require(ReplicatedStorage.Shared.Types)
const createCameraShot = require(script.Parent.utilities.createCameraShot)
const sideView = require(script.Parent.utilities.sideView)

const CONFIG = GiftConfig.HoldCamera

-- How far a camera can go from `from` towards `to` before it gets too close to something
const function getFreeDistance(from: Vector3, to: Vector3, params: RaycastParams): number
	const path = to - from
	const result = workspace:Spherecast(from, CONFIG.CameraRadius, path, params)

	return if result then result.Distance - CONFIG.CameraRadius else path.Magnitude
end

const function isFree(from: Vector3, to: Vector3, params: RaycastParams): boolean
	const path = to - from

	-- The sphere doesn't notice what it already touches at the start, the ray does
	return workspace:Spherecast(from, CONFIG.CameraRadius, path, params) == nil
		and workspace:Raycast(from, path, params) == nil
end

-- The gift and the players don't hide the view of themselves
const function createSightParams(gift: Types.LuckyGift): RaycastParams
	const ignored: { Instance } = { gift }

	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignored, player.Character)
		end
	end

	const params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignored

	return params
end

-- Roblox keeps one prompt per key and picks it by the view of the camera. When the camera moves, a gift nearby could
-- take over and cancel the hold, so the others go out of reach. Returns a function that brings them back.
const function disableOtherPrompts(gift: Types.LuckyGift): () -> ()
	const distances: { [ProximityPrompt]: number } = {}

	for _, other in CollectionService:GetTagged(GiftConfig.Tag) do
		const prompt = other:FindFirstChildWhichIsA("ProximityPrompt", true)

		if prompt and other ~= gift then
			distances[prompt] = prompt.MaxActivationDistance
			prompt.MaxActivationDistance = 0
		end
	end

	return function()
		for prompt, distance in distances do
			prompt.MaxActivationDistance = distance
		end
	end
end

const function showGift(shot: createCameraShot.CameraShot, gift: Types.LuckyGift)
	const character = Players.LocalPlayer.Character
	const root = character and character.PrimaryPart

	if not root then
		return
	end

	const camera = workspace.CurrentCamera :: Camera
	const viewport = camera.ViewportSize
	const playerPosition = root.Position
	const giftPosition = gift.prompt.Position
	const focus = playerPosition:Lerp(giftPosition, CONFIG.GiftFocus)

	-- The focus isn't always in the middle, so the farther one decides. Roblox hides a prompt that is off the screen.
	const halfWidth = math.max((playerPosition - focus).Magnitude, (giftPosition - focus).Magnitude) + CONFIG.Margin
	const fitDistance = sideView.getFitDistance(halfWidth * 2, CONFIG.FieldOfView, viewport.X / viewport.Y)
	const endDistance = math.max(CONFIG.Distance, fitDistance)
	const startDistance = endDistance * CONFIG.StartScale

	const cameraPosition = camera.CFrame.Position
	const directions = sideView.getViewDirections(playerPosition, giftPosition, cameraPosition, CONFIG.Angles)
	const lift = Vector3.yAxis * math.tan(math.rad(CONFIG.Elevation))
	const sightParams = createSightParams(gift)
	-- On its way the camera mustn't go through the players and the gift either
	const pathParams = RaycastParams.new()

	for _, horizontal in directions do
		const direction = (horizontal + lift).Unit
		const freeDistance = getFreeDistance(focus, focus + direction * startDistance, sightParams)

		if freeDistance < fitDistance then
			continue
		end

		const from = focus + direction * freeDistance
		const to = focus + direction * math.min(endDistance, freeDistance)

		-- The camera moves in while it is still on its way, so it stays between these two lines
		if isFree(cameraPosition, from, pathParams) and isFree(cameraPosition, to, pathParams) then
			shot.show({
				from = from,
				to = to,
				focus = focus,
				sightTarget = giftPosition,
				sightParams = sightParams,
			})
			return
		end
	end

	-- No free way to any of them: the player keeps the normal camera
end

const function start()
	const shot = createCameraShot({
		fieldOfView = CONFIG.FieldOfView,
		blendSpring = CONFIG.BlendSpring :: createCameraShot.SpringOptions,
		returnSpring = CONFIG.ReturnSpring :: createCameraShot.SpringOptions,
		moveSpring = CONFIG.PushSpring :: createCameraShot.SpringOptions,
		sightGap = CONFIG.CameraRadius,
	})

	Observers.observeTag(GiftConfig.Tag, function(gift: Types.LuckyGift)
		const prompt = gift.prompt.ProximityPrompt
		const janitor = Janitor.new()

		janitor:Add(
			prompt.PromptButtonHoldBegan:Connect(function()
				const enableOtherPrompts = disableOtherPrompts(gift)

				-- Also runs when the gift is removed in the middle of a hold
				janitor:Add(function()
					shot.release()
					enableOtherPrompts()
				end, true, "Hold")
				showGift(shot, gift)
			end),
			"Disconnect"
		)

		janitor:Add(
			prompt.PromptButtonHoldEnded:Connect(function()
				janitor:Remove("Hold")
			end),
			"Disconnect"
		)

		return function()
			janitor:Destroy()
		end
	end, { workspace })
end

return { start = start }
