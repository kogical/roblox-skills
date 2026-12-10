---
name: roblox-ui-iteration
description: >-
  The build, screenshot, critique and fix loop for Roblox UI: capturing every UI
  mode, out-of-bounds and clipping checks, Device Emulator passes on desktop,
  mobile and console, stress cases (long names, localization, huge numbers,
  input spam, accessibility settings), and a P0 to P3 audit format, scaled to
  the size of the change. Use after building a screen or changing a layout,
  before calling UI work done, or when the user asks to "check it on mobile",
  "polish this screen", "review the HUD" or "why does this look off".
license: MIT
compatibility: >-
  Screenshot checks need a way to capture Roblox Studio, such as a Studio MCP
  server.
metadata:
  author: kogical
  version: "1.0.0"
---

# Roblox UI Iteration

Don't call Roblox UI done based on reading the code alone. Layout math, text wrapping, contrast against the 3D world, safe-area collisions and cross-platform proportions routinely look fine in code and break on screen. Work in a loop instead, whatever UI framework you use:

1. **Build** or change the screen.
2. **Capture** it in every relevant mode and device viewport.
3. **Critique** each capture against the checks below, defects first.
4. **Fix** the worst defects (P0 before P3) and go back to step 2.

Stop when a full pass finds no P0 or P1 defects, and report any P2 and P3 defects you chose to leave.

**Scale the effort to the change.** A color or copy tweak needs one capture of the affected screen. A layout change needs the affected screens on a phone and a desktop viewport. A new screen, or UI work before a release, gets every mode, the full device matrix and the stress cases below.

**If you can't take screenshots** (no capture tool, a headless session), say so. Ask the user for screenshots of the affected screens, or report the UI as unverified with a short list of what to check. Don't describe how it looks as if you'd seen it.

## Capture

- If you can take screenshots (for example through a Studio MCP server), take them after building a screen, after layout changes, and for each device viewport. They are cheap and catch what code review misses:
  - Elements spilling past their parent or the viewport edge.
  - Overlapping labels, broken `UIListLayout` or `UIGridLayout` spacing, squashed icons.
  - Text that is unreadable against the scene, too small on a TV or too large on a phone.
  - Collisions with the top bar, notches or the mobile thumbstick.
- Don't take duplicate screenshots when nothing changed. Critique each one against the checks below before moving on.

### Capture every mode

- Capture each UI mode (lobby, gameplay, death or spectate, results), not just the one the game starts in. If a mode is hard to reach in a playtest, render it from a story or a temporary edit-mode mount, then remove the mount.
- Look for defects before anything positive. Check specifically for: elements overlapping or nearly touching, elements that don't belong in this mode, placeholder values, clipped text, and a lone word wrapped onto its own line. "No defects found after checking these" is a valid result; don't invent problems to fill a quota.
- **Never claim "no overlap", "no clipping" or "looks clean" without having inspected the screenshot for exactly that.** An unverified claim is worse than a reported defect.

## Layout checks

- **Nothing out of bounds.** No text, button, badge, tooltip or dropdown extends past the viewport or is silently cut off by `ClipsDescendants`.
- **Popovers stay on screen.** Tooltips and context menus near an edge flip or clamp inward.
- **Safe areas.** Interactive elements clear the top bar (`CoreUISafeInsets`, `GuiService.TopbarInset`), notches and rounded corners, the mobile thumbstick and jump button, and `5` to `10`% TV overscan.
- **`ScrollingFrame`s fit their content.** `AutomaticCanvasSize` matches the content: no unreachable last row, no long empty scroll, no sticky header covering rows.

## Device matrix

For new screens and before releases, test in Studio's Device Emulator, and with real input devices when you can. If you can't drive the emulator, ask the user to check the rows that matter for the change.

| Device | Check |
| :--- | :--- |
| Phone, landscape and portrait | Text is neither tiny nor clipped. Touch targets are at least `44` to `48` px with `8` px gaps. Nothing is hover-only. Bottom corners are clear of the thumbstick and jump button. Controls are within thumb reach. |
| Tablet (4:3, 3:2) | Cards and grids don't stretch. Proportions sit between phone and desktop. |
| Desktop (1080p, 4K, ultrawide) | Panels don't stretch edge to edge on ultrawide (`UISizeConstraint` max). Targets are at least `24` to `32` px. Hover states and tooltips respond quickly. |
| Console (TV and gamepad) | Every menu, tab, grid and modal works without the virtual cursor. The D-pad moves focus in a logical order. Focus is visible from across a room. `B`/Circle backs out. Shoulder buttons switch tabs. Text is readable from the couch. The HUD respects `5` to `10`% overscan. |

## Stress cases

Run every data-driven screen through worst-case input before shipping.

| Case | Passes when |
| :--- | :--- |
| Longest names | A 20-character display name and a 20-character username (`WWWWWWWWWWWWWWWWWWWW`) truncate cleanly without pushing siblings out of bounds. |
| Localization | Strings 1.5 times longer than English (German, Russian, French) wrap or flex without clipping or overlapping. |
| Extreme numbers | `0`, `-1`, `999,999,999` and `99:59` stay aligned. Use compact formats (`1.2M`) where space is tight. |
| All five data states | Loading, empty, error or offline, partial (1 or 2 items) and overflowing (100+ items) each look intentional. |
| Input spam | Mashing open and close, sweeping across hover targets, or double-clicking buy or ready never snaps an animation, opens two modals or fires an action twice. |
| Accessibility settings | With `PreferredTransparency` at `0`, `PreferredTextSize` at `Largest` and `ReducedMotionEnabled` on, every layout stays intact and readable. |
| Low-end mobile | At low graphics quality, no `CanvasGroup` renders blank and no text flickers or disappears. |
| Bright and dark scenes | The HUD stays readable over bright sky or snow and over dark interiors. |

## Reporting

### Audit priorities

Report defects from most to least severe:

- **P0, blocking:** controls out of bounds or clipped, console navigation broken or dependent on the virtual cursor, modal focus not trapped, no way to close or go back, touch targets too small, missing error or disabled states.
- **P1, platform and accessibility:** text too small or too large on some device, collisions with the top bar, notches, overscan or thumbstick, low contrast over the scene, hardcoded `[E]` instead of device-aware hints, `GuiService` accessibility settings ignored, counters that jitter, too many distinct font sizes.
- **P2, visual consistency:** uneven spacing, mismatched corner radii, misalignment, boxes nested inside boxes, stretched aspect ratios.
- **P3, motion:** missing press feedback, entrances from scale `0`, transitions over `300` ms, tweening `Size` inside layouts, animations that can't be interrupted, a `CanvasGroup` left visible at `GroupTransparency = 1`.

### Motion audit table

When reviewing animations, report them in this form:

| Element | Issue | Before | After | Why |
| :--- | :--- | :--- | :--- | :--- |
| Item card | Bouncy hover, layout jitter | `Elastic` Out, `450` ms, tweens `Size` in a `UIGridLayout` | Fast, critically damped spring (damping `1`) on `UIScale` `1.0` to `1.02` | Removes layout thrashing and overshoot |
| Context menu | Grows from zero at the center | Scale `0` to `1`, center anchor, `320` ms | Scale `0.94` to `1.0` with a fade, anchored to the trigger edge, `180` ms | Shows where it came from and removes the pop |
