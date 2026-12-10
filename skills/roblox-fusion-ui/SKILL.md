---
name: roblox-fusion-ui
description: >-
  Building Roblox client UI with Fusion 0.3: scoped APIs, component structure,
  New Type Solver workarounds, StyleSheet tokens, springs and tweens,
  accessibility and gamepad wiring, and UI Labs stories. Use when creating,
  editing or reviewing Fusion components, screens, HUDs, menus or .story.luau
  files, or when the user asks to "build a menu", "add a button" or "write a
  story" in a Fusion project. Do not use for Fusion 0.2 code or for UI built
  with React-lua or plain instances (use roblox-ui-guidelines).
license: MIT
compatibility: >-
  Roblox projects using Fusion 0.3. UI Labs is optional, for stories.
metadata:
  author: kogical
  version: "1.0.0"
---

# Fusion 0.3 UI

Fusion is client UI only; on the server, use a cleanup library such as Trove. Build client UI with [Fusion 0.3](https://elttob.uk/Fusion/0.3/) plus Roblox `StyleSheet`. Keep components presentational and reactive, and put game logic in controllers or stores.

These are defaults that fill gaps. If the project already structures its Fusion code differently, the user asks for something else, or the Fusion docs show a better way, follow that.

This skill covers *how* to build UI in Fusion. Pair it with:

- `roblox-ui-guidelines` for engine pitfalls, motion rules, scaling, accessibility and cross-platform input.
- `roblox-ui-iteration` for screenshot verification, device testing and stress cases.

## Fusion 0.3 API (never write Fusion 0.2)

- **Scoped methods only:** `scope:New`, `scope:Value`, `scope:Computed`, `scope:Observer`, `scope:ForValues`, `scope:Spring`, `scope:Tween`, `scope:doCleanup()`. Never call `Fusion.New`, `Fusion.Computed`, `Fusion.Value` or `Fusion.Cleanup` as free functions.
- **Root scope:** `const scope = Fusion.scoped(Fusion)`.
- **Child scopes:** every component takes `scope: Fusion.Scope<typeof(Fusion)>` as its first parameter. If it owns state, springs or observers, it creates `const innerScope = scope:innerScope()` so the parent's cleanup destroys everything.
- **Reading state:**
  - Inside `Computed` and `ForValues`, read with the `use` parameter, never `:get()`.
  - Outside a reactive graph, read with `Fusion.peek(stateObject)`.
  - Never yield inside `Computed` or `Observer` callbacks.
- **Special keys:** `Fusion.Children`, `Fusion.OnEvent("Activated")`, `Fusion.OnChange("AbsoluteSize")`, `Fusion.Out("Text")`, `Fusion.Attribute("...")`, and `Fusion.Tag` for `CollectionService` and `StyleSheet` tags.

## New Type Solver workarounds

- **Generic inference in conditionals.** When `UsedAs<T>` inference fails, pass the type explicitly: `use<<boolean>>(isHovered)`, `peek<<boolean>>(props.disabled)`. This avoids `:: any` casts.
- **Springs.** `scope:Spring` widens `T` with `nil`. Wrap each once in a generic helper that casts at the boundary (with a `-- Type boundary:` comment) and call it with an explicit type: `spring<<Color3>>(scope, goal, 40, 1)`. The reference example shows the helper.
- **Children arrays.** Type child lists like this:
  ```luau
  const children: Fusion.Child = { ... } :: { [unknown]: Fusion.Child }
  ```

## Components and tokens

- **Tokens live in `StyleSheet`.** Put colors, type sizes, corner radii, strokes and shadows in `StyleSheet` rules instead of hardcoding `Color3` values and font sizes in components.
- **Small typed primitives.** Extract reusable pieces (`ActionButton`, `Surface`, `Label`, `Badge`) with typed variant props (`Fusion.UsedAs<ButtonVariant>`) instead of copying `scope:New` trees between screens.
- **Reactive props by default.** Type every prop as `Fusion.UsedAs<T>` unless it cannot be reactive, such as a callback (`onActivated: () -> ()`).
- **Gate by UI mode.** Derive one `uiMode` computed at the root and mount whole clusters per mode, rather than mounting everything and toggling pieces inside.

## Motion

Durations, scales and the engine pitfalls (`CanvasGroup`, `TextSize`, `AutoButtonColor`) are in `roblox-ui-guidelines`. In Fusion:

- **`scope:Spring` for interactive states** (hover, press, reveal scale). Springs take speed and damping, not a duration: use a fast spring with damping `0.85` to `1.0`. They retarget smoothly when input is spammed.
- **`scope:Tween` for fades**, such as `GroupTransparency` on a `CanvasGroup`, and bind `Visible` to `false` once fully faded.
- **Accessibility.** Keep shared reactive values for `GuiService.ReducedMotionEnabled`, `PreferredTransparency` and `PreferredTextSize` at the root, so every component reacts to them without its own listeners.

## Input and focus

- **Gamepad navigation.** Set `Selectable`, `SelectionGroup` (to trap focus in modals), `SelectionImageObject` and explicit `NextSelection*` properties, and give every modal a close handler bound to `Escape` and the gamepad back button.
- **Input hints.** Render key and button hints with `InputActionLabel` bound to an IAS `InputAction` (a beta feature; otherwise build them from `InputAction.PreferredBinding`), and attach on-screen touch buttons with `InputBinding.UIButton`. Never hardcode `[E]`.
- **Safe areas and sizes.** Set `ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets` on interactive `ScreenGui`s (use `None` only for full-bleed backgrounds). Enforce minimum sizes with `UISizeConstraint` (at least 44 px for touch) and use `UIAspectRatioConstraint` on icons and cards.

## Stories with UI Labs

1. Give every screen-level component a sibling story file (`HealthBar.story.luau` next to `HealthBar.luau`) that [UI Labs](https://ui-labs.luau.page/) discovers through a `.storybook.luau` file. Use the Fusion story format (`fusion = Fusion`, `controls`, `props.scope`, `props.target`).
2. Expose stress-case `controls` in each story: `disabled`, `loading`, `empty`, 20-character names, strings 1.5 times longer than English, `999,999,999` counters, and every variant. This lets you check overflow and device scaling interactively. Take screenshots when checking layouts in Studio.
3. Run the project's type check and linters after every change.

## Reference

- Fusion 0.3 documentation: [elttob.uk/Fusion/0.3](https://elttob.uk/Fusion/0.3/). Read it instead of relying on memory, which tends to mix in the 0.2 API.
- [references/fusion-component.luau](references/fusion-component.luau): typed primitives with reactive props, hover springs, press feedback and scoped cleanup.
