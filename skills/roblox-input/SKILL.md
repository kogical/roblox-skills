---
name: roblox-input
description: >-
  Player input on Roblox with the Input Action System (InputContext,
  InputAction, InputBinding): why it replaces ContextActionService and
  UserInputService for gameplay, supporting keyboard, gamepad and touch from one
  definition, contexts per game state, input hints with PreferredInput and
  InputActionLabel, and when UserInputService is still the right tool. Use when
  adding or changing controls, keybinds, on-screen touch buttons or button
  prompts, or when the user asks to "add a keybind", "make it work on mobile" or
  "support controllers".
license: MIT
metadata:
  author: kogical
  version: "1.0.0"
---

# Roblox Input

Use the **Input Action System (IAS)** for gameplay input. ContextActionService is being sunset. Check the current docs (`create.roblox.com/docs/input/input-action-system`) for exact properties before building; this skill only covers the choices.

These are defaults that fill gaps. If the project already handles input differently, the user asks for something else, or the current docs show a better way, follow that. Don't migrate working input code during an unrelated task; offer it instead.

## The model

| Piece | What it is |
| :--- | :--- |
| `InputContext` | A group of actions for one game state (gameplay, menu, vehicle). Has `Enabled`, `Priority` and `Sink`. |
| `InputAction` | One thing the player does ("Jump", "Sprint", "Steer"), with a `Type`: `Bool`, `Direction1D`, `Direction2D`, `Direction3D` or `ViewportPosition`. |
| `InputBinding` | One hardware input for its action: a key or button, composite directions (`Up`, `Down`, `Left`, `Right`), an on-screen button (`UIButton`), modifiers, thresholds and scale. |

Contexts are instances, usually in a folder in `ReplicatedStorage`, so they can be authored in Studio (Input Action Manager) or created from code.

## Why it beats the alternatives

| Old way | Problem | IAS |
| :--- | :--- | :--- |
| `UserInputService.InputBegan` with `if input.KeyCode == ...` per device | Separate code paths per device; touch usually forgotten | One action, one binding per device, one handler |
| `ContextActionService:BindAction` with priority juggling | Being sunset; priorities are global and hard to reason about | Contexts with explicit `Priority`; `Sink` blocks lower contexts for the same keys |
| Connecting and disconnecting handlers when a menu opens | Leaks, double connections, missed disconnects | Toggle `InputContext.Enabled` |
| Hand-built mobile buttons wired to separate code | Diverges from keyboard behavior | `InputBinding.UIButton` points at any `GuiButton`; it triggers the same action |
| Hardcoded `[E]` prompts | Wrong on gamepad and touch, wrong after rebinding | `InputActionLabel` or `InputAction.PreferredBinding` |
| `UserInputService` events in gameplay under Server Authority | Not predicted | Read `InputAction` state inside `BindToSimulation()` (see `roblox-server-authority`) |

## Every platform, from the start

- **Give every action a keyboard/mouse, gamepad and touch binding.** The Input Action Manager warns about missing ones. A binding with a `KeyCode` ignores its `UIButton`, so use separate bindings per device.
- **Don't guess the device.** `TouchEnabled`, `KeyboardEnabled` and `LastInputType` misfire on touchscreen laptops and phones with controllers. Use `UserInputService.PreferredInput` (`KeyboardAndMouse`, `Gamepad`, `Touch`) and update when it changes.
- **Input hints:** `InputActionLabel` shows the right glyph and follows device switches and rebinds with no code. It's in beta at the time of writing (File > Beta Features); if it isn't available, build hints from `InputAction.PreferredBinding` and `UserInputService:GetImageForKeyCode` / `GetStringForKeyCode`.
- **Respect default and reserved controls.** Movement, camera, jump and the Roblox menu have defaults players know. Some inputs (`Esc`, `F9`, gamepad `Start`, and more) are reserved and can't be overridden. Override defaults only with a reason, using a higher-priority context with `Sink`.
- **Default controls on IAS:** Roblox's default player scripts use IAS when `Workspace.PlayerScriptsUseInputActionSystem` is enabled (Server Authority turns it on). Scripts can't set it; ask the user to set it in Studio if it's off.
- **Haptics:** pair important actions (confirm, hit, error) with a subtle `HapticEffect` on gamepad and mobile. Pair them with sound through `roblox-audio`.

## Handling input

| Instead of | Do |
| :--- | :--- |
| Using `StateChanged` for a held thumbstick | `StateChanged` fires only when the value changes. For continuous analog input, read `GetState()` each frame and scale by delta time. |
| `InputAction:Fire()` to simulate input | It's deprecated. Add an `InputBinding` with `Type = Scriptable` and call `InputBinding:Fire(state)`; scriptable bindings ignore hardware input. |
| Sprint, crouch or dash as input scripts that change `Humanoid` properties, in a game using the Character Controller Library | CCL abilities with an action slot, which binds their input through IAS (see `roblox-character-controller`) |
| One giant context for everything | One context per game state (gameplay, menu, vehicle, spectating), switched on and off as the state changes |
| Rebinding by editing `KeyCode`s scattered across scripts | Change the binding instance; handlers and `InputActionLabel` follow automatically |
| Running gameplay logic from client input alone | Input is a request. The server validates the result (see `roblox-development`). |

## When UserInputService is still right

Use `UserInputService` (or `GuiService`) for things IAS doesn't model. Check the current IAS docs first, since its coverage keeps growing.

- **Cursor and mouse state:** `MouseBehavior` (lock the cursor), `MouseIconEnabled`, `GetMouseLocation`.
- **Device preference:** `PreferredInput`, as above.
- **"Press any key" capture** for a rebinding screen.
- **Multi-touch gestures** such as pinch and rotate, if IAS doesn't cover them yet.
- **Text entry:** `TextBox` focus and `TextBoxFocused`.
- **UI navigation:** gamepad selection uses `GuiService.SelectedObject` and the `Selectable` and `NextSelection*` properties on UI (see `roblox-ui-guidelines`).
- **Quick debug keybinds** that will never ship.

Don't use `Player:GetMouse()` and the `Mouse` object for new code; several of its members are deprecated and IAS's `ViewportPosition` action or `UserInputService` covers it.

## Testing

Test every action with keyboard and mouse, the Studio Controller Emulator, and the Device Emulator in touch mode. The Input Action Manager's debug view shows each action's live value during a solo playtest. If you can't run these yourself, ask the user to, or say which devices are untested.
