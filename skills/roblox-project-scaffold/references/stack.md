# The Default Stack

What the scaffold installs and why. Use this to explain choices to the user in one line each, and to swap pieces when the user already prefers something else. Versions and engine settings were last checked in December 2026; check the current docs and best-practices list for anything that has changed.

## Tools (`rokit.toml`)

| Tool | Job | If the user prefers something else |
| :--- | :--- | :--- |
| [Rokit](https://github.com/rojo-rbx/rokit) | Installs and pins the tools below per project | Aftman or Foreman: keep their manifest (`aftman.toml`, `foreman.toml`) and add the same tools to it. Rokit can read both. |
| [Rojo](https://rojo.space) | Syncs `src/` into Studio | Argon: adapt the project file and `roblox-rojo` advice to it. |
| [Wally](https://wally.run) | Luau package manager | Pesde: use its manifest instead of `wally.toml`. |
| [wally-package-types](https://github.com/JohnnyMorganz/wally-package-types) | Re-exports package types so luau-lsp sees them | Not needed without Wally. |
| [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) | Type checking in the editor and in `check.sh` | Keep. |
| [selene](https://github.com/Kampfkarren/selene) | Lints bugs and deprecated APIs | Keep unless they use another Luau linter. |
| [StyLua](https://github.com/JohnnyMorganz/StyLua) | Formats code | Keep. |
| [Blink](https://github.com/1Axen/blink) | Generates typed networking code | Zap or ByteNet: swap the generator, keep the same rules. |

`assets/rokit.toml` pins versions known to work together. Install those for the scaffold. Once the project runs, offer to upgrade (`rokit update`), then rerun `./scripts/check.sh`.

**Installing Rokit itself** (needs approval):

- macOS and Linux: `curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash`
- Windows (PowerShell): `Invoke-RestMethod https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | Invoke-Expression`

New terminals pick up `~/.rokit/bin` on their own. Your current shell doesn't, so call Rokit by full path or prepend that folder to `PATH` for the rest of the session.

**Studio plugin:** with Rojo installed, `rojo plugin install` installs the matching Rojo plugin into Studio.

## Packages (`wally.toml`)

| Package | Job |
| :--- | :--- |
| Fusion 0.3 | Reactive client UI (see `roblox-fusion-ui`) |
| Trove | Cleanup of connections, instances and per-player state |
| Tree | Finding instances by path instead of `WaitForChild` chains |
| LemonSignal | Typed events between modules |
| ProfileStore (server) | Saving player data with session locking |

Fill in `wally.toml` `name` as `owner/project` in lowercase.

## Engine settings

New projects start on Roblox's current systems, not the ones they replace. These are Studio settings: the user sets them in the Properties window or Avatar Settings (most can't be written by scripts or MCP tools), and you read them back through the Studio MCP server to verify, or ask the user to confirm. Check the MCP best-practices tool first: this list goes stale, and beta features may have shipped or changed.

| Setting | Effect for the game | Replaces |
| :--- | :--- | :--- |
| Workspace `AuthorityMode = Server` (if chosen in the wizard) | Blocks movement hacks; also turns on streaming, fixed-rate physics, deferred events and IAS player scripts | Client-owned movement |
| Character Controller Library (Avatar Settings > Movement; may need the AvatarAbilities beta) | Moves like sprint and dash are easy to add and tune | `Humanoid` movement tweaks |
| Workspace `PlayerScriptsUseInputActionSystem = Enabled` | Default controls run on the Input Action System | ContextActionService-based player scripts |
| StarterPlayer `AvatarJointUpgrade = Enabled` | Avatars use the new joint system now, instead of switching under a finished game later (it becomes mandatory for R15) | `Motor6D` joints |
| SoundService `CharacterSoundsUseNewApi = Enabled`, `DefaultListenerLocation = Camera` or `Character` | Character sounds and new audio use the Audio API (see `roblox-audio`) | `Sound`, `SoundGroup`, `SoundEffect` |
| VoiceChatService `UseAudioApi = Enabled` (only if the game uses voice chat) | Voice runs through the same audio system | Legacy voice routing |

New code then follows the same direction: CCL abilities and Animation Graphs for characters, the Audio API for sound, `StyleSheet` for UI styling, `TextChatService` for chat. `roblox-development` lists more.

## Language settings

- `.luaurc`: strict mode and all lints on.
- `luau-lsp` runs with `LuauSolverV2` (the New Type Solver) in both `check.sh` and the editor settings.
- See `roblox-modern-luau` for the coding conventions these settings enforce.

## Editor

Recommend VS Code with the extensions in `assets/.vscode/extensions.json` (luau-lsp, StyLua, selene). If the user uses another editor, skip `.vscode/` and point them to luau-lsp's setup for that editor. Installing extensions needs approval like any other install.

## Operating system

The scripts in `assets/scripts/` are bash. On macOS and Linux they run as they are. On Windows, either use Git Bash (installed with Git) or rewrite them in PowerShell. Pick one and tell the user how to run them.

## Rojo supervisor

`rojo-supervisor.sh` (in this folder) keeps `rojo serve` running in tmux, restarts it on crashes, and gives agents health exit codes. It is a **reference, not a template**: it assumes Linux and tmux. Offer it only if the user wants agents to manage Rojo in the background, and adapt it to their OS (an `lsof` check on macOS, PowerShell on Windows). Otherwise run `rojo serve` as a background process, or ask the user to keep it open in its own terminal (see `roblox-rojo`).
