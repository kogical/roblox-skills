--!strict
-- Example: an Input Action System dash with a cooldown under Server Authority.
-- Engine rules this follows (check the current docs; limits can change):
--   1. Write attributes on predicted instances only inside RunService:BindToSimulation().
--   2. Never yield inside a bound function.
--   3. Use time(), which is synchronized and rewinds during resimulation.
--   4. Only the first 64 attributes on an instance replicate; names and string
--      values are at most 50 characters.
-- Under Server Authority, read the InputAction cloned under each Player, so the
-- client and the server see the same input for a frame.

const RunService = game:GetService("RunService")

export type DashConfig = {
	read cooldownSeconds: number,
	read readyAtAttribute: string,
}

const DEFAULT_CONFIG: DashConfig = {
	cooldownSeconds = 3.0,
	readyAtAttribute = "Combat.DashReadyAt",
}

const module = {}

-- One binding per device. A binding with a KeyCode ignores its UIButton, so touch
-- gets its own binding pointing at an on-screen button.
function module.createDashInputContext(
	parent: Instance,
	touchButton: GuiButton?
): (InputContext, InputAction)
	const context = Instance.new("InputContext")
	context.Name = "CombatInputContext"
	context.Enabled = true
	context.Parent = parent

	const dashAction = Instance.new("InputAction")
	dashAction.Name = "Dash"
	dashAction.Type = Enum.InputActionType.Bool
	dashAction.Parent = context

	const keyboardBinding = Instance.new("InputBinding")
	keyboardBinding.Name = "KeyboardDash"
	keyboardBinding.KeyCode = Enum.KeyCode.Q
	keyboardBinding.Parent = dashAction

	const gamepadBinding = Instance.new("InputBinding")
	gamepadBinding.Name = "GamepadDash"
	gamepadBinding.KeyCode = Enum.KeyCode.ButtonX
	gamepadBinding.Parent = dashAction

	if touchButton then
		const touchBinding = Instance.new("InputBinding")
		touchBinding.Name = "TouchDash"
		touchBinding.UIButton = touchButton
		touchBinding.Parent = dashAction
	end

	return context, dashAction
end

-- Runs inside the simulation on both sides. Returns true on the frame a dash starts.
function module.stepDash(character: Model, dashAction: InputAction, config: DashConfig?): boolean
	const resolvedConfig = config or DEFAULT_CONFIG
	const now = time()

	const rawReadyAt: unknown = character:GetAttribute(resolvedConfig.readyAtAttribute)
	const readyAt = if typeof(rawReadyAt) == "number" then (rawReadyAt :: any) :: number else 0

	const rawPressed: unknown = dashAction:GetState()
	const isPressed = typeof(rawPressed) == "boolean" and ((rawPressed :: any) :: boolean)

	if isPressed and now >= readyAt then
		character:SetAttribute(
			resolvedConfig.readyAtAttribute,
			now + resolvedConfig.cooldownSeconds
		)
		return true
	end
	return false
end

-- onDash applies the dash impulse. It runs inside the simulation, so it must not
-- yield; play effects from RenderStepped instead.
function module.bindCharacterDash(
	character: Model,
	dashAction: InputAction,
	onDash: (character: Model) -> ()
): RBXScriptConnection
	return RunService:BindToSimulation(function(_deltaTime: number)
		if module.stepDash(character, dashAction) then
			onDash(character)
		end
	end)
end

return module
