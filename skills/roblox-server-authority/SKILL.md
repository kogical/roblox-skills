---
name: roblox-server-authority
description: >-
  Rules for Roblox games with Server Authority on (Workspace.AuthorityMode =
  Server): what it changes, BindToSimulation constraints, predicted attribute
  limits, reading input inside the simulation, and streaming-safe references;
  plus when to recommend turning it on. Use when writing or debugging gameplay
  simulation in a Server Authority game, when the user mentions
  "rubber-banding", "misprediction", "rollback" or "BindToSimulation", or when
  deciding whether a game should use Server Authority. Do not use for discrete
  events such as purchases or votes.
license: MIT
compatibility: >-
  Roblox experiences with Server Authority enabled, or deciding whether to
  enable it.
metadata:
  author: kogical
  version: "1.0.0"
---

# Server Authority

**Check first.** This skill's rules apply only when Workspace `AuthorityMode` is `Server`. Without it, follow the classic client-server model and skip to "Should the game use it?".

These are defaults that fill gaps. If the project already solves something differently, the user asks for something else, or the current docs (`create.roblox.com/docs/projects/server-authority`) show a better way, follow that.

With Server Authority on, the server runs the game and each client predicts its own input instantly, rolling back when it guessed wrong. Use it for **continuous, predicted simulation**: movement, dashes, speed modifiers, weapon and ability input. Send **discrete events** and UI state (purchases, votes, pings, inventory updates) over remotes or the project's networking layer (see `roblox-blink`).

## Should the game use it?

Turning it on changes engine behavior project-wide and can break older scripts and Toolbox kits. Never switch it on without asking.

| Game | Recommendation |
| :--- | :--- |
| Competitive, PvP, fast action, physics that must be fair | Recommend it: it blocks speed, fly and teleport hacks without custom anti-cheat |
| Casual (obby, tycoon, social hangout, story) | Optional. It still blocks movement cheats, but costs more care with existing kits and scripts. |
| An existing game with lots of legacy code | Only with the user's agreement and a plan to test everything |

The user sets `AuthorityMode` in the Properties window; most of the settings it changes can't be written by scripts or MCP tools. You can read them back to verify.

## What it turns on

Setting `AuthorityMode` to `Server` also sets these. Design as if all of them are on:

- `StreamingEnabled`: distant instances may not exist on the client (see `roblox-replication`).
- `SignalBehavior = Deferred`: event handlers run later in the frame, not instantly.
- `UseFixedSimulation`: simulation runs at a fixed rate.
- `NextGenerationReplication`
- `PlayerScriptsUseInputActionSystem`: default controls run on the Input Action System.

## Simulation rules

- **Gameplay lives in functions bound with `RunService:BindToSimulation()`**, in one `ModuleScript` in `ReplicatedStorage` that a server `Script` and a client script both require and bind, so prediction and the server run the same code.
- **Write attributes on predicted instances only inside bound functions.** Writes from anywhere else aren't tracked for rollback.
- **Never yield inside a bound function.** No `*Async` calls, no `task.wait`, no `WaitForChild`.
- **`Destroy()` and reparenting error inside bound functions.** Record the intent in an attribute, then do it outside (for example in `PostSimulation` on the server).
- **Use `time()`** for timing; `tick()`, `os.time()` and `os.clock()` aren't synchronized and don't rewind.
- **Keep visual effects out of the simulation.** Play them from `RenderStepped` on the client.
- **Attribute limits** (check the docs; these can change): only the first 64 attributes on an instance replicate, names are at most 50 characters, and string values at most 50 characters.
- **Tools aren't fully supported** inside the simulation yet. Check the docs before building equippable items.

## Input inside the simulation

Read `InputAction` state with `GetState()` inside bound functions, from the actions cloned under each `Player`, so client and server see the same input for a frame. `UserInputService` events and `StateChanged` handlers don't take part in prediction. For everything else about input, see `roblox-input`. For character abilities, see `roblox-character-controller`; their callbacks already run in both simulations.

## Streaming-safe references

- Never assume a distant instance exists on the client.
- Refer to world entities (pickups, enemies, rooms) by compact numeric IDs over the network, and use `InstanceHandle` attributes for links between instances.

## Example

[references/server-authority-ias.luau](references/server-authority-ias.luau): an Input Action System dash action and a fixed-step cooldown written inside `BindToSimulation()`.
