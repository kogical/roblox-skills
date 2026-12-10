# Architecture

## Decisions

Choices made with the project owner during setup. Change them only with the owner's agreement, and record the change here.

| Decision | Choice | Why |
| :--- | :--- | :--- |
| Server Authority | DECISION | REASON |
| Character Controller Library | DECISION | REASON |
| Target platforms | DECISION | REASON |
| Existing code or models | DECISION | REASON |
| Version control | DECISION | REASON |

## Engine settings

Set during setup. Code assumes these; don't switch back without the owner's agreement.

| Setting | Value |
| :--- | :--- |
| Workspace `AuthorityMode` | SETTING |
| Character Controller Library | SETTING |
| Workspace `PlayerScriptsUseInputActionSystem` | Enabled |
| StarterPlayer `AvatarJointUpgrade` | Enabled |
| SoundService `CharacterSoundsUseNewApi` | Enabled |
| SoundService `DefaultListenerLocation` | Camera or Character |

New code uses the current systems: CCL abilities for movement, the Input Action System for input, Animation Graphs for animation, the Audio API (`AudioPlayer`, `AudioEmitter`, `Wire`, built from code at runtime) for sound, `StyleSheet` for UI styling, and `AnimationConstraint` joints (no `Motor6D` edits).

## Tools

| Tool | Job |
| :--- | :--- |
| Rokit | Installs and pins every command-line tool below (`rokit.toml`) |
| Rojo | Syncs files in `src/` into Roblox Studio |
| Wally | Installs Luau packages (`wally.toml`) |
| luau-lsp | Type checks the code with the New Type Solver |
| selene | Lints for bugs and deprecated APIs |
| StyLua | Formats code |
| Blink | Generates typed networking code from `net/*.blink` |

## Commands

```bash
./scripts/install.sh   # install tools and packages (after cloning, or after editing rokit.toml / wally.toml)
rojo serve             # start syncing (keep it running), then press Connect in the Rojo plugin in Studio
./scripts/check.sh     # type check, lint and format check; must pass before finishing a change
stylua src/            # format all code
blink net/NAME.blink   # regenerate networking code after editing a schema
```

## Layout

```text
src/
  server/   ServerScriptService.Server: game rules, data, validation (init.server.luau starts services)
  client/   StarterPlayerScripts.Client: input, UI, effects (init.client.luau starts controllers)
  shared/   ReplicatedStorage.Shared: types, config and pure helpers used by both sides
net/        Blink schemas, created with the first one (generated code goes to src/*/Net/Generated/)
docs/       This file and other design notes
```

The place file lives in Roblox, not in this repository. Rojo syncs code into it; maps, models and lighting are built in Studio and saved by publishing the place.

## Boundaries

- **The server decides.** Anything that affects other players, currency, inventory or progress is validated and changed on the server. The client only asks.
- **Shared code is pure.** `src/shared/` holds no state and has no side effects, so both sides can require it safely.
- **No Fusion on the server.** Fusion is for client UI. Server cleanup uses Trove.
- **Two kinds of networking.** Blink carries discrete events and data sync (purchases, votes, inventory, player data). Movement and abilities use Server Authority prediction when it is enabled.
- **Startup is explicit.** `init.server.luau` and `init.client.luau` require each service or controller in order and call `init()`. No framework, no hidden discovery.

## Packages

| Package | Used for |
| :--- | :--- |
| Fusion 0.3 | Client UI |
| Trove | Cleaning up connections and instances |
| Tree | Finding instances by path |
| LemonSignal | Typed events between modules |
| ProfileStore | Saving player data (server only) |
