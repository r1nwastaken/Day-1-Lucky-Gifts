--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

const Ripple = require(ReplicatedStorage.Packages.Ripple)

const RESTORE_STEP = "CameraShotRestore"
const APPLY_STEP = "CameraShotApply"

export type SpringOptions = typeof(Ripple.config.default)

type View = {
	camera: Camera,
	cframe: CFrame,
	fieldOfView: number,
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
}

export type CameraShot = {
	-- Looks at `focus` while it moves from `from` to `to`. During another shot it goes on from where it is.
	show: (from: Vector3, to: Vector3, focus: Vector3) -> (),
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
	-- What the camera scripts have set this frame
	local playerView: View? = nil

	-- The camera scripts turn the camera from its current CFrame, so they mustn't see the shot
	const function restorePlayerView()
		if playerView then
			playerView.camera.CFrame = playerView.cframe
			playerView.camera.FieldOfView = playerView.fieldOfView
			playerView = nil
		end
	end

	const function applyShot(deltaTime: number)
		const alpha = weight:step(deltaTime)
		const shot = CFrame.lookAt(position:step(deltaTime), focus:step(deltaTime))

		if weight:idle() and weight:getGoal() == 0 then
			isRunning = false
			RunService:UnbindFromRenderStep(RESTORE_STEP)
			RunService:UnbindFromRenderStep(APPLY_STEP)
			return
		end

		const camera = workspace.CurrentCamera :: Camera
		const view: View = { camera = camera, cframe = camera.CFrame, fieldOfView = camera.FieldOfView }

		playerView = view
		camera.CFrame = view.cframe:Lerp(shot, alpha)
		camera.FieldOfView = math.lerp(view.fieldOfView, options.fieldOfView, alpha)
	end

	return {
		show = function(from: Vector3, to: Vector3, target: Vector3)
			if not isRunning then
				isRunning = true
				position:setPosition(from)
				position:halt()
				focus:setPosition(target)
				focus:halt()

				const cameraPriority = Enum.RenderPriority.Camera.Value
				RunService:BindToRenderStep(RESTORE_STEP, cameraPriority - 1, restorePlayerView)
				RunService:BindToRenderStep(APPLY_STEP, cameraPriority + 1, applyShot)
			end

			position:setGoal(to)
			focus:setGoal(target)
			weight:setGoal(1, options.blendSpring)
		end,
		release = function()
			weight:setGoal(0, options.returnSpring)
		end,
	}
end

return createCameraShot
