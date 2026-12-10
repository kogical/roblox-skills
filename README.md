# Roblox Skills

[Agent Skills](https://agentskills.io) for building Roblox games with coding agents such as Claude Code, Codex and Cursor.

Out of the box, coding agents write Roblox code from years-old training data: `wait()` and `spawn()`, `Humanoid.WalkSpeed` movement, hand-rolled `RemoteEvent`s, Fusion 0.2 syntax, `TextScaled` everywhere, menus a gamepad can't reach. With these skills installed, the agent writes strict, current Luau, uses Roblox's newer systems, avoids the UI bugs that only show up on phones and consoles, and checks its own UI in Studio before calling it done.

The skills fill gaps; they don't override better information. What the user asks for comes first, then the project's own tools and conventions, then the current Roblox docs, and only then these defaults. Each skill works in projects that don't use the stack it prefers (no Server Authority, plain `RemoteEvent`s, a different UI library) and won't push a migration without asking.

Their defaults lean on `--!strict` Luau with the New Type Solver, Rojo, Wally packages, and Roblox's current systems (the Character Controller Library, the Input Action System, the Audio API, Server Authority where it fits) over their legacy equivalents. Engine facts were last checked against the Creator Hub docs in December 2026.

## Install

```bash
# Pick skills interactively
npx skills add kogical/roblox-skills

# List the skills without installing
npx skills add kogical/roblox-skills --list

# Install specific skills, or all of them
npx skills add kogical/roblox-skills --skill roblox-modern-luau roblox-ui-guidelines
npx skills add kogical/roblox-skills --skill '*'

# Install for your user instead of the current project
npx skills add kogical/roblox-skills -g
```

You can also copy a folder from `skills/` into your agent's skills directory (for example `.claude/skills/` or `.agents/skills/`).

## Skills

| Skill | Use it for |
| :--- | :--- |
| [`roblox-project-scaffold`](skills/roblox-project-scaffold/SKILL.md) | One-time, heavily opinionated setup of a new game repo for users without a preferred stack, run as a short wizard: Rokit, Rojo, Wally, strict Luau, lint and check scripts, agent docs and Git. Never overrides tools the user already chose. |
| [`roblox-development`](skills/roblox-development/SKILL.md) | How to approach any feature: grounding in current docs and the Studio MCP best-practices list, built-in engine systems over custom ones, sourcing assets, planning and multiplayer testing. |
| [`roblox-replication`](skills/roblox-replication/SKILL.md) | What exists where and when: client load order, when `WaitForChild` is and isn't needed, replication direction, where scripts run, event ordering, streaming and SLIM. |
| [`roblox-modern-luau`](skills/roblox-modern-luau/SKILL.md) | Strict Luau conventions: `const`, native string requires, typing and casting, and legacy APIs with their modern replacements. |
| [`roblox-input`](skills/roblox-input/SKILL.md) | The Input Action System on keyboard, gamepad and touch, device-aware prompts, haptics, and when `UserInputService` is still the right tool. |
| [`roblox-character-controller`](skills/roblox-character-controller/SKILL.md) | Character Controller Library abilities instead of `Humanoid` movement hacks, the `AnimationConstraint` avatar joints, and Animation Graphs. |
| [`roblox-audio`](skills/roblox-audio/SKILL.md) | The Audio API instead of `Sound`: players, emitters, wires, faders and effects built from code at runtime. |
| [`roblox-server-authority`](skills/roblox-server-authority/SKILL.md) | Games with Server Authority on: what it changes, `BindToSimulation()` rules and limits, and when to recommend it. |
| [`roblox-blink`](skills/roblox-blink/SKILL.md) | Networking with any layer: picking the channel, validating every client message, syncing client data, and Blink schemas in Blink projects. |
| [`roblox-fusion-ui`](skills/roblox-fusion-ui/SKILL.md) | Fusion 0.3 components, New Type Solver workarounds, `StyleSheet` tokens, springs, gamepad wiring and UI Labs stories. |
| [`roblox-ui-guidelines`](skills/roblox-ui-guidelines/SKILL.md) | Roblox UI engine pitfalls: scaling, `TextScaled`, `CanvasGroup`, safe insets, motion timing, accessibility settings and cross-platform input. Works with any UI framework. |
| [`roblox-ui-iteration`](skills/roblox-ui-iteration/SKILL.md) | The build, screenshot, critique and fix loop, scaled to the size of the change: UI modes, a device matrix, stress cases and a P0 to P3 audit format. |
| [`roblox-rojo`](skills/roblox-rojo/SKILL.md) | Working in a Rojo project: running `rojo serve` without blocking, when to wait for Studio, checking sync before playtests, and using the Studio MCP server. |

### Example prompts

The agent loads the matching skills on its own. Some prompts that do:

- "I have an idea for a Roblox game, can you set it up?" → `roblox-project-scaffold`
- "Add a dash with a cooldown that works on keyboard and controller." → `roblox-character-controller`, `roblox-input`
- "Add footstep sounds and a music volume slider." → `roblox-audio`
- "Add a trading system between players." → `roblox-development`, `roblox-blink`
- "My script errors with 'Infinite yield possible'." → `roblox-replication`
- "Add a keybind to open the inventory, and make it work on controller." → `roblox-input`
- "Let players ping items for their team." → `roblox-blink`
- "Build a shop menu in Fusion and check it on mobile and console." → `roblox-fusion-ui`, `roblox-ui-guidelines`, `roblox-ui-iteration`
- "The HUD text is blurry and sometimes disappears on my phone." → `roblox-ui-guidelines`
- "My changes aren't showing up in Studio." → `roblox-rojo`

Each skill stands alone. Some refer to each other by name (for example, `roblox-fusion-ui` points to the two `roblox-ui-*` skills), so they work best installed together.

## Libraries the skills assume

- [Fusion 0.3](https://elttob.uk/Fusion/0.3/) for client UI
- [Blink](https://github.com/1Axen/blink) for networking
- [Trove](https://sleitnick.github.io/RbxUtil/api/Trove/), [Tree](https://sleitnick.github.io/RbxUtil/api/Tree/) and [LemonSignal](https://github.com/Data-Oriented-House/LemonSignal) for cleanup, instance lookups and signals
- [UI Labs](https://ui-labs.luau.page/) for component stories

These are defaults. If your project uses different libraries, the skills follow the project, and the engine rules still apply.

## Example code

The `.luau` files under each skill's `references/` folder type-check under `luau-lsp` with `LuauSolverV2` and pass `selene` and `stylua` (config in [`stylua.toml`](stylua.toml)). They are examples, not a library: copy and adapt them.

## Contributing

Issues and pull requests are welcome. Roblox APIs change quickly, so corrections with a link to the current Creator Hub docs are especially useful. Keep each `SKILL.md` under 500 lines, keep the frontmatter `name` equal to the folder name, and write descriptions that say both what the skill covers and when to use it.

## License

[MIT](LICENSE)
