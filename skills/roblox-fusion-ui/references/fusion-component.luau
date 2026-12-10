--!strict
-- Example: reusable Fusion 0.3 primitives with reactive UsedAs<T> props and scoped cleanup.
-- Client only. Never require Fusion on the server.
-- Colors are inline to keep this file self-contained; real projects keep them in a StyleSheet.

const Fusion = require("@game/ReplicatedStorage/Packages/Fusion")

const Children = Fusion.Children
const OnEvent = Fusion.OnEvent
const peek = Fusion.peek

export type Scope = Fusion.Scope<typeof(Fusion)>
export type ButtonVariant = "Primary" | "Danger" | "Ghost"

export type SurfaceProps = {
	read size: Fusion.UsedAs<UDim2>,
	read position: Fusion.UsedAs<UDim2>?,
	read anchorPoint: Fusion.UsedAs<Vector2>?,
	read children: Fusion.Child?,
}

export type LabelProps = {
	read text: Fusion.UsedAs<string>,
	read textSize: Fusion.UsedAs<number>?,
	read layoutOrder: Fusion.UsedAs<number>?,
}

export type ActionButtonProps = {
	read label: Fusion.UsedAs<string>,
	read variant: Fusion.UsedAs<ButtonVariant>?,
	read disabled: Fusion.UsedAs<boolean>?,
	read layoutOrder: Fusion.UsedAs<number>?,
	read onActivated: () -> (),
}

export type ConfirmPromptProps = {
	read message: Fusion.UsedAs<string>,
	read canConfirm: Fusion.UsedAs<boolean>,
	read onConfirm: () -> (),
}

const VARIANT_COLORS: { [ButtonVariant]: Color3 } = {
	Primary = Color3.fromRGB(235, 168, 52),
	Danger = Color3.fromRGB(214, 69, 65),
	Ghost = Color3.fromRGB(48, 54, 62),
}

const TEXT_COLOR = Color3.fromRGB(238, 242, 246)
const SURFACE_COLOR = Color3.fromRGB(22, 26, 31)
const PRESS_SCALE = 0.96

-- Under the New Type Solver, scope:Spring widens T with nil. Wrap it once at a typed boundary
-- and call the wrapper with an explicit type: spring<<Color3>>(scope, goal, speed, damping).
const function spring<T>(
	scope: Scope,
	goal: Fusion.UsedAs<T>,
	speed: number,
	damping: number
): Fusion.StateObject<T>
	-- Type boundary: Fusion 0.3 Spring generic inference widens T with nil under LuauSolverV2.
	return ((scope :: any):Spring(goal, speed, damping) :: any) :: Fusion.StateObject<T>
end

const module = {}

function module.surface(scope: Scope, props: SurfaceProps): Frame
	return scope:New("Frame")({
		Name = "Surface",
		Size = props.size,
		Position = props.position or UDim2.fromScale(0, 0),
		AnchorPoint = props.anchorPoint or Vector2.zero,
		BackgroundColor3 = SURFACE_COLOR,
		BorderSizePixel = 0,
		[Children] = props.children,
	}) :: Frame
end

function module.label(scope: Scope, props: LabelProps): TextLabel
	return scope:New("TextLabel")({
		Name = "Label",
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		RichText = true,
		Font = Enum.Font.BuilderSans,
		Text = props.text,
		TextColor3 = TEXT_COLOR,
		TextSize = props.textSize or 16,
		LayoutOrder = props.layoutOrder or 0,
	}) :: TextLabel
end

function module.actionButton(scope: Scope, props: ActionButtonProps): TextButton
	const innerScope = scope:innerScope()
	const isHovered = innerScope:Value(false)
	const isPressed = innerScope:Value(false)

	const isDisabled = innerScope:Computed(function(use: Fusion.Use): boolean
		return props.disabled ~= nil and use<<boolean>>(props.disabled)
	end)

	const targetColor = innerScope:Computed(function(use: Fusion.Use): Color3
		const variant: ButtonVariant = if props.variant ~= nil
			then use<<ButtonVariant>>(props.variant)
			else "Primary"
		const baseColor = VARIANT_COLORS[variant]
		if use<<boolean>>(isDisabled) then
			return baseColor:Lerp(Color3.fromRGB(30, 30, 30), 0.65)
		end
		if use<<boolean>>(isHovered) then
			return baseColor:Lerp(Color3.fromRGB(255, 255, 255), 0.12)
		end
		return baseColor
	end)

	const targetScale = innerScope:Computed(function(use: Fusion.Use): number
		return if use<<boolean>>(isPressed) and not use<<boolean>>(isDisabled)
			then PRESS_SCALE
			else 1
	end)

	return innerScope:New("TextButton")({
		Name = "ActionButton",
		Size = UDim2.fromOffset(180, 44),
		LayoutOrder = props.layoutOrder or 0,
		AutoButtonColor = false,
		BackgroundColor3 = spring<<Color3>>(innerScope, targetColor, 40, 1),
		Text = props.label,
		TextColor3 = TEXT_COLOR,
		Font = Enum.Font.BuilderSansBold,
		TextSize = 16,
		[OnEvent("MouseEnter")] = function()
			isHovered:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			isHovered:set(false)
			isPressed:set(false)
		end,
		[OnEvent("MouseButton1Down")] = function()
			isPressed:set(true)
		end,
		[OnEvent("MouseButton1Up")] = function()
			isPressed:set(false)
		end,
		[OnEvent("Activated")] = function()
			if not peek<<boolean>>(isDisabled) then
				props.onActivated()
			end
		end,
		[Children] = {
			-- Press feedback animates a UIScale, never Size, so parent layouts don't reflow.
			innerScope:New("UIScale")({
				Scale = spring<<number>>(innerScope, targetScale, 50, 1),
			}),
		},
	}) :: TextButton
end

function module.confirmPrompt(scope: Scope, props: ConfirmPromptProps): Frame
	const innerScope = scope:innerScope()

	const isConfirmDisabled = innerScope:Computed(function(use: Fusion.Use): boolean
		return not use<<boolean>>(props.canConfirm)
	end)

	const children: Fusion.Child = {
		innerScope:New("UIListLayout")({
			Padding = UDim.new(0, 12),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		module.label(innerScope, {
			text = props.message,
			layoutOrder = 1,
		}),
		module.actionButton(innerScope, {
			label = "Confirm",
			disabled = isConfirmDisabled,
			layoutOrder = 2,
			onActivated = props.onConfirm,
		}),
	} :: { [unknown]: Fusion.Child }

	return module.surface(innerScope, {
		size = UDim2.fromOffset(320, 120),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		children = children,
	})
end

return module
