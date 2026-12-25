--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

const Ripple = require(ReplicatedStorage.Packages.Ripple)

const UserGameSettings = UserSettings():GetService("UserGameSettings")

const RESTORE_STEP = "CameraShotRestore"
const APPLY_STEP = "CameraShotApply"

export type SpringOptions = typeof(Ripple.config.default)

type View = {
	camera: Camera,
	cframe: CFrame,
	fieldOfView: number,
	rotationType: Enum.RotationType,
}

export type Shot = {
	-- The camera looks at `focus` while it moves from `from` to `to`
	from: Vector3,
	to: Vector3,
	focus: Vector3,
	-- Stays in sight: when something gets in between, the camera moves towards it, so it stays at the same place on
	-- the screen. `sightParams` say what can get in between.
	sightTarget: Vector3,
	sightParams: RaycastParams,
}

export type Options = {
	-- Degrees
	fieldOfView: number,
	-- How the camera goes from the player's view to the shot
	blendSpring: SpringOptions,
	-- How it goes back
	returnSpring: SpringOptions,
	-- How the camera moves within the shot
	moveSpring: SpringOptions,
	-- Studs between the camera and whatever gets in the way of the sight target
	sightGap: number,
}

export type CameraShot = {
	-- During another shot the camera goes on from where it is
	show: (shot: Shot) -> (),
	-- Goes back to the player's view
	release: () -> (),
}

-- Blends a shot over the default camera. The camera scripts keep running, so the way back always ends at the view the
-- player has at that moment, and the shot can be released at any time without a jump.
const function createCameraShot(options: Options): CameraShot
	const weight = Ripple.createSpring(0, options.blendSpring)
	const position = Ripple.createSpring(Vector3.zero, options.moveSpring)
	const focus = Ripple.createSpring(Vector3.zero, options.moveSpring)
	local isRunning = false
	local current: Shot? = nil
	-- What the camera scripts have set this frame
	local playerView: View? = nil

	-- The camera scripts turn the camera from its current CFrame, so they mustn't see the shot
	const function restorePlayerView()
		if playerView then
			playerView.camera.CFrame = playerView.cframe
			playerView.camera.FieldOfView = playerView.fieldOfView
			UserGameSettings.RotationType = playerView.rotationType
			playerView = nil
		end
	end

	-- Moves the camera towards the sight target, as far as something is in the way, times `amount`
	const function keepInSight(cframe: CFrame, shot: Shot, amount: number): CFrame
		const offset = cframe.Position - shot.sightTarget
		const result = workspace:Raycast(shot.sightTarget, offset, shot.sightParams)

		if not result then
			return cframe
		end

		const free = shot.sightTarget + offset.Unit * math.max(0, result.Distance - options.sightGap)

		return cframe.Rotation + cframe.Position:Lerp(free, amount)
	end

	const function applyShot(deltaTime: number)
		const alpha = weight:step(deltaTime)
		const shotCFrame = CFrame.lookAt(position:step(deltaTime), focus:step(deltaTime))
		const shot = current :: Shot

		if weight:idle() and weight:getGoal() == 0 then
			isRunning = false
			RunService:UnbindFromRenderStep(RESTORE_STEP)
			RunService:UnbindFromRenderStep(APPLY_STEP)
			return
		end

		const camera = workspace.CurrentCamera :: Camera
		const view: View = {
			camera = camera,
			cframe = camera.CFrame,
			fieldOfView = camera.FieldOfView,
			rotationType = UserGameSettings.RotationType,
		}
		-- While it is shown it is in sight all the time. On the way back it gives way to the player's view bit by bit,
		-- so that the end has no jump.
		const sight = if weight:getGoal() == 1 then 1 else alpha

		playerView = view
		camera.CFrame = keepInSight(view.cframe:Lerp(shotCFrame, alpha), shot, sight)
		camera.FieldOfView = math.lerp(view.fieldOfView, options.fieldOfView, alpha)
		-- In shift lock the character turns to where the camera looks, and would spin after the shot
		UserGameSettings.RotationType = Enum.RotationType.MovementRelative
	end

	return {
		show = function(shot: Shot)
			current = shot

			if not isRunning then
				isRunning = true
				position:setPosition(shot.from)
				position:halt()
				focus:setPosition(shot.focus)
				focus:halt()

				const cameraPriority = Enum.RenderPriority.Camera.Value
				RunService:BindToRenderStep(RESTORE_STEP, cameraPriority - 1, restorePlayerView)
				RunService:BindToRenderStep(APPLY_STEP, cameraPriority + 1, applyShot)
			end

			position:setGoal(shot.to)
			focus:setGoal(shot.focus)
			weight:setGoal(1, options.blendSpring)
		end,
		release = function()
			weight:setGoal(0, options.returnSpring)
		end,
	}
end

return createCameraShot
