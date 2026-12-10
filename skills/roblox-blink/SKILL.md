---
name: roblox-blink
description: >-
  Client-server networking on Roblox: choosing between remote events,
  server-set attributes and predicted state, validating every client message on
  the server, keeping client data in sync by sending the full state once and
  then only changes, and writing Blink (.blink) schemas when the project uses
  Blink. Use when adding or changing remotes, .blink files or client data
  stores, or when the user asks to "add a remote", "send this to the client",
  "sync player data" or "validate client input". Do not use for predicted
  movement or ability input.
license: MIT
compatibility: >-
  Any Roblox networking layer. The schema section applies to projects that
  generate networking code with Blink (github.com/1Axen/blink).
metadata:
  author: kogical
  version: "1.0.0"
---

# Networking and Client Data Sync

These are defaults that fill gaps. If the project already networks differently, the user asks for something else, or the current docs show a better way, follow that.

## Pick the channel

| What you're sending | Use |
| :--- | :--- |
| Discrete events and requests: actions, votes, pings, purchases, end-of-round results | Remote events (Blink events in a Blink project) |
| Per-player data the UI shows: currency, inventory, settings | The full state once, then changes (below) |
| Long-lived state on an instance that changes now and then and every client should see: a door's open state, a player's team, the round phase | Attributes set by the server. They replicate on their own and late joiners get the current value, so no remote is needed. |
| Per-tick movement and ability state, in a game with Server Authority on | Attributes written inside `BindToSimulation()` (see `roblox-server-authority`) |

## The server trusts nothing

This applies to every networking layer, including plain `RemoteEvent`s.

- Validate **every** client message in the server handler before changing any state:
  - Types and numeric bounds: reject `NaN`, negative numbers and out-of-range IDs.
  - Ownership, distance and game-state preconditions.
  - Cooldowns and rate limits.
- Route every change to saved or replicated state through **one server write path**, so each change also sends the matching update to the client.
- **Refer to world entities by compact IDs** (pickups, enemies, rooms as small integers), not instances. Packets stay small, and the reference still works when the instance has streamed out on the client.

## Keep client data in sync: full state once, then changes

This is a pattern built from ordinary events, not a library feature.

- When a player joins (or a round resets), the server sends **one event with the full state** the client needs, for example `PlayerStateLoaded { coins, inventory, settings }`.
- After that, it sends **small change events** (`CoinsChanged`, `ItemAdded`) whenever something changes.
- On the client, one store per area (currency, inventory) holds the state. Only the network listeners write to it; UI reads the store and never touches network code. Use whatever state the project's UI already uses (Fusion values, React state, plain tables with a signal).

## Blink projects

Only when the project already uses [Blink](https://github.com/1Axen/blink), or the user asks for it. Don't migrate another networking layer to Blink without asking.

- **Declare remotes in `.blink` schemas** and use the generated `--!strict` server and client modules instead of raw `RemoteEvent`s.
- **Change the contract first.** Update the schema and shared types before writing server handlers, client stores or UI.
- **Keep generated code out of linting and formatting.** Generate it into one folder per side (for example `src/*/Net/Generated/`) that the type checker, linter and formatter ignore, and never edit it by hand.
- Check the Blink docs for the current syntax; generated API names depend on options such as `Casing`.

## Examples

- [references/example.blink](references/example.blink): a Blink schema with server and client events
- [references/blink-and-store.luau](references/blink-and-store.luau): a client store fed by Blink events, exposed as Fusion state
