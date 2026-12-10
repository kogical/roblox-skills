---
name: roblox-development
description: >-
  How to approach any Roblox feature: grounding in current Roblox docs and best
  practices before writing code (the Studio MCP server's best-practices list and
  skills, Creator Hub docs), preferring built-in engine systems, where to source
  assets, and planning and testing work so it holds up in a live multiplayer
  server. Use before planning or building a Roblox feature or level, or when
  unsure whether an API or approach is current.
license: MIT
metadata:
  author: kogical
  version: "1.0.0"
---

# Roblox Development

This skill is about where to look and how to approach the work. It doesn't explain how to build any particular system; the current docs do that better than memory.

## How to use these skills

The `roblox-*` skills are defaults that fill gaps, not rules that override better information. In order of priority:

1. What the user asks for.
2. What the project already does (its tools, libraries, conventions and recorded decisions).
3. What the current Roblox docs say.
4. These skills.

If you find a better approach than a skill suggests, use it and tell the user why.

## Ground yourself first

Roblox replaces APIs and recommended patterns faster than model training data keeps up. What you remember is often outdated. Before planning a feature or touching an engine API:

1. **Check what's current.** If a Roblox Studio MCP server is connected, call its best-practices tool (named `get_best_practices` at the time of writing). It lists which systems Roblox recommends, what they replace, and what is deprecated.
2. **Load the MCP server's own skills.** These are separate from the `roblox-*` skills here: list them (`list_roblox_skills`) and load every one that fits the task (`get_roblox_skill`), not just the first.
3. **Read the docs for anything else.** With the MCP server, fetch Creator Hub pages as Markdown (its `http_get` tool takes `create.roblox.com/docs/...md` URLs): read a guide page in full, and query an API reference page for the member you need. Without it, search create.roblox.com/docs on the web.
4. **Prefer the docs over memory** when they disagree, and over third-party tutorials, which age quickly.
5. **Say what you couldn't verify.** If a fact can't be confirmed, tell the user instead of presenting a guess as current.

Tool names vary between MCP server versions. If a tool named here doesn't exist, look for the equivalent, and fall back to web search.

## Prefer what the engine provides

Before designing a system, check whether Roblox already has one. Signposts (look each up before use; this list goes stale too):

| Need | Look at |
| :--- | :--- |
| Character movement and abilities (sprint, dash, climb) | Character Controller Library (see `roblox-character-controller`) |
| Player input on every device | Input Action System (see `roblox-input`) |
| Cheat-resistant movement and physics | Server Authority (see `roblox-server-authority`) |
| Character animation logic | Animation Graphs |
| Sound | The Audio API (see `roblox-audio`) |
| UI theming, hover and press states | `StyleSheet` styling and transitions |
| Chat | `TextChatService` |
| "Press E to interact" | `ProximityPrompt` |
| Behavior shared by many objects | `CollectionService` tags |
| Repeatable builds (stairs, fences, shelves) that resize | `ProceduralModel` |
| Distant scenery and crowds that stay visible | SLIM (beta; see `roblox-replication`) |
| 2D, isometric or top-down views | Orthographic camera (`Camera.ProjectionType`; a Studio beta that published games may not support yet) |
| NPC navigation | `PathfindingService` |
| Players who joined together as a party | The Party API (`Player.PartyId`, `SocialService`) |
| Shared state across servers | `MemoryStoreService`, `MessagingService` |
| Live tuning and experiments | `ConfigService` |
| Leaderboards | Built-in Friends and Global leaderboards |
| Analytics | `AnalyticsService` |

## Look it up before touching these

These areas have rules that are easy to get wrong and expensive to fix. Read the current docs (or the MCP best-practices entry) before changing them, even if the change looks small:

- Saving player data (DataStores, session locking, keys that include the player's ID so data deletion requests work)
- Player identity: new code identifies players with `Player.User` / `User.Id` (domain-scoped IDs) instead of `Player.UserId`. Existing saves, leaderboards and data deletion templates may be keyed by `UserId`; check the docs before changing any key, and never switch keys without migrating the data.
- Selling anything (developer products, game passes, receipt processing)
- Paid random items such as eggs, crates and spins (policy checks, showing odds)
- Text one player writes that others can see (filtering, rate limits)
- Teleporting between places or servers
- Anything that runs on the client but affects other players

## Building and sourcing assets

- **Build levels at edit time.** Make rooms, set pieces and props as saved `Model`s, by hand, with edit-time builder scripts, or as `ProceduralModel`s. At runtime, clone saved models instead of generating geometry in code.
- **Where to get assets**, roughly in this order:
  1. **Greybox:** plain parts on a consistent grid (4 or 8 studs) to test the layout first.
  2. **Generated:** the MCP server's generation tools, if it has any (meshes, materials, textures, animations).
  3. **Vetted libraries:** the Creator Store, and CC0 packs such as Kenney, Quaternius, KayKit, Poly Pizza, ambientCG and Poly Haven.
  4. **Custom:** models made or kitbashed in Blender.
- **Clean every imported model:** delete unknown scripts (Toolbox models can hide malicious ones), stray welds and oversized textures, and check anchoring, collision and scale before reusing it.

## Plan before coding

For each feature, answer these before writing code:

- **Who decides?** The server owns anything that affects other players, progress or currency. The client asks; the server validates and decides.
- **Where does the state live,** and how does each client learn about it (replicated instances, attributes, remotes)? See `roblox-replication`.
- **What happens to players who** join late, leave midway, respawn, or have no saved data yet?
- **What can fail** (DataStore errors, purchases, teleports, missing instances), and what does the player see when it does?
- **What's the smallest version** that can be playtested?

## Test like a live server

A one-player playtest hides most multiplayer bugs. Before calling a feature done, test with a local server and two or more players, with network latency added (50 to 150 ms each way), as a brand-new player, and as a late joiner. If the MCP server offers network simulation, device simulation, profiling or unit-testing skills, use them. If you can't run a test yourself, ask the user to, or list it as untested in your summary.

## Related skills

- `roblox-modern-luau`: how to write the code
- `roblox-replication`: what exists where, and when
- `roblox-blink`: networking and client data sync
- `roblox-input`, `roblox-character-controller`, `roblox-audio`: input, characters, sound
- `roblox-server-authority`: games with Server Authority on
- `roblox-ui-guidelines` and `roblox-ui-iteration`: UI
