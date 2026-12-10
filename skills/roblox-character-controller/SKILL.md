---
name: roblox-character-controller
description: >-
  Character movement and rigs on current Roblox systems: the Character
  Controller Library (CCL) abilities instead of Humanoid WalkSpeed, JumpPower and
  ChangeState hacks, the AnimationConstraint avatar joints that replace Motor6D,
  and Animation Graphs. Use when adding or changing sprinting, dashing,
  crouching, double jumps, climbing, ragdolls, aiming poses or character
  animation, or when code edits Motor6D C0/C1 or Humanoid movement properties.
license: MIT
metadata:
  author: kogical
  version: "1.0.0"
---

# Characters: Movement, Joints and Animation

Roblox is moving characters onto three newer systems. Check the current docs (or the Studio MCP best-practices tool) before building on any of them; they're changing quickly.

These are defaults that fill gaps. If the project already does this differently, the user asks for something else, or the current docs show a better way, follow that.

## Character Controller Library (CCL)

CCL replaces `Humanoid` movement with **abilities** (running, jumping, climbing, swimming and your own) that work with or without Server Authority. Roblox recommends it for new games.

**Check whether the game uses it first.** It's selected in Studio under Avatar Settings > Movement. If that option is missing, the place may need the AvatarAbilities beta (File > Beta Features); writing custom abilities needs that beta too. The user does both; scripts can't.

- **Game uses CCL:** tune built-in abilities through their configuration, and add custom abilities for new moves. Don't mix in `Humanoid.WalkSpeed`, `JumpPower` or `ChangeState()` changes; they fight the controller.
- **Game doesn't use CCL:** `Humanoid` properties are the normal way to change movement. Suggest CCL when the user wants several new moves, but ask before switching; it changes how every character moves.

| Instead of | With CCL |
| :--- | :--- |
| A `UserInputService` sprint or dash script that edits `Humanoid` | An ability with `Input` set (`Mode = "Press"` for a dash, `"Hold"` or `"Toggle"` for a sprint). Its action slot gives it keyboard, gamepad and on-screen touch bindings. |
| Boolean flags and cooldown timers scattered across scripts | Labels and timed labels (`TimedLabels.OnStop = { DashCooldown = 2 }`) checked in `StartsWhen` |
| `if` chains deciding which move wins | `Blocks`, `Stops`, `Suspends` and `ExclusiveGroup` priorities |
| `Humanoid:ChangeState()` to force a state | An ability whose conditions start it |

Rules that hold for every ability:

- **Callbacks never yield** (`task.wait`, `WaitForChild`, `*Async`) and can't call some DataModel functions such as `Destroy()`. Set an attribute in the callback and react to it from a regular script.
- **Callbacks run in both the client's prediction and the server's simulation.** Keep them deterministic and store data in `abilityCtx.State` (replicated) or `abilityCtx.Local` (scratch), not on `abilityCtx` itself.
- **Abilities are added on the server**; the docs show the current API for adding and configuring them.

## Avatar joints (AnimationConstraint)

R15 avatars are switching from `Motor6D` joints to `AnimationConstraint` and `BallSocketConstraint` joints, mandatory for every R15 game from February 18, 2027 (`StarterPlayer.AvatarJointUpgrade` opts in early). R6 and saved `Motor6D` rigs don't change.

| Instead of | Do |
| :--- | :--- |
| `IsA("Motor6D")`, writing `C0`/`C1`/`Part0`/`Part1` | Find joints by class and name; pose through `joint.Transform` on the client (in `PreSimulation`) |
| Moving rig attachments to pose | `IKControl` for look-at and reaching |
| Ragdolls that swap `Motor6D`s for `BallSocketConstraint`s | `StarterPlayer.CharacterBreakJointsOnDeath = false`, and the built-in ball sockets |

When touching old character code, check for `Motor6D` assumptions even if the task is about something else, and tell the user what will break.

## Animation Graphs

An animation graph is one asset that blends, layers and switches clips with state machines. Scripts load it like a clip and only set its parameters (`track:SetParameter(name, value)`); the engine blends and replicates it.

| Instead of | Do |
| :--- | :--- |
| Scripts choosing which track plays, `AdjustWeight` blending, `Animate` script edits | A graph built in the Graph Editor, driven by a few number and boolean parameters |

The user builds the graph in Studio; give them the parameter names your code sets.

## Related skills

- `roblox-input`: actions outside CCL abilities.
- `roblox-server-authority`: predicted movement and the simulation rules, when the game has Server Authority on.
