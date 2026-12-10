---
name: roblox-project-scaffold
description: >-
  Heavily opinionated one-time setup of a new Roblox game repository with Rojo,
  Rokit, Wally, strict Luau, linting, a check script, agent docs and Git, run as
  a short wizard. For users who have a game idea but no preferred stack, often
  non-programmers. Use when the user says "make me a Roblox game", "start a new
  Roblox project" or "set up Rojo", or when a Roblox repo is missing its
  toolchain. Do not use for day-to-day feature work, or to replace tools the
  user already chose.
license: MIT
compatibility: >-
  Needs a terminal with internet access to install Rokit, tools and packages,
  and Roblox Studio. The bundled scripts are bash; adapt them on Windows.
metadata:
  author: kogical
  version: "1.0.0"
---

# Roblox Project Scaffold

This skill is **heavily opinionated on purpose**. It is for when the user has a game idea but no particular stack in mind, often someone who doesn't code. People who know which tools they want usually set the project up themselves; with them, follow their lead and use this skill only to fill gaps.

It is for setting a project up once, not for daily work. After scaffolding, the other `roblox-*` skills take over.

## Rules

- **The user's preferences win.** If the user names a tool, library or setting (Aftman instead of Rokit, Argon instead of Rojo, R6, no Fusion), use it. Never replace something they chose with this skill's default. If you know a better option than a default here, suggest it.
- **Never silently overwrite.** In an existing repo, add only what's missing. If a file exists and differs from the template (`AGENTS.md`, `.gitignore`), propose the additions as a diff and ask.
- **Ask about what the player will notice, decide the plumbing yourself.** Don't quiz a non-programmer about lint rules or folder names.
- **One approval for every install.** Rokit, tools, packages, the Studio plugin, editor extensions, the GitHub CLI, other skills and global Git settings are listed together in the step 3 review, with a one-line reason each.
- **Talk in plain language.** Explain each step in one sentence a non-programmer can follow. Tell the user up front that setup comes first and the game itself comes next.

## Workflow

Copy this checklist and track progress:

```text
- [ ] 1. Look at what exists
- [ ] 2. Run the setup wizard
- [ ] 3. Review the stack and approve installs
- [ ] 4. Set up Git
- [ ] 5. Write the files
- [ ] 6. Install
- [ ] 7. Connect Studio
- [ ] 8. Verify
- [ ] 9. Commit and hand off
```

### 1. Look at what exists

Check before asking anything:

- **Where to put the project.** If the current folder is an existing Roblox project, use it. If it's empty and clearly meant for this game, use it. Otherwise (a home folder, an unrelated repo), create a new folder named after the game's slug (step 2) and work there.
- **Existing Roblox repo:** note which of `default.project.json`, `rokit.toml` / `aftman.toml` / `foreman.toml`, `wally.toml`, `.luaurc`, `selene.toml`, `stylua.toml`, `scripts/`, `AGENTS.md`, `.git` already exist. You will only add the rest.
- **A `package.json` with `roblox-ts`:** this skill's Luau setup doesn't apply. Stop and tell the user.
- **The machine:** the OS, and whether `git`, `rokit`, `rojo`, `gh` and `node`/`npx` are available. Note what's missing for the step 3 install list.

### 2. Run the setup wizard

Follow [references/wizard.md](references/wizard.md): three short messages, each choice explained in two or three sentences about the real-world effect, with a recommendation and a default for "I don't know". Always ask about Server Authority, platforms and Git, even if the user wants you to pick the tools. Skip anything the user already answered.

From the game's name, derive:

- `PROJECT_NAME`: a lowercase slug of letters, digits and hyphens (`My Cool Obby!` → `my-cool-obby`). Use it for the folder, the Rojo project and the GitHub repository.
- `OWNER`: the user's GitHub username in lowercase if known, otherwise `local`. It only labels the Wally package.

### 3. Review the stack and approve installs

Show one short table: the wizard's answers, the things decided without asking (from `wizard.md`), and every install with where it goes. Use [references/stack.md](references/stack.md) for one-line explanations and for swapping in tools the user prefers. Ask for one yes covering all of it; let the user strike items.

### 4. Set up Git

Unless the user declined, follow [references/git-and-github.md](references/git-and-github.md): `git init -b main` before writing files, so the scaffold itself is the first commit.

### 5. Write the files

Copy from `assets/`, skipping or diffing anything that already exists:

| Asset | Fill in |
| :--- | :--- |
| `default.project.json` | `PROJECT_NAME` |
| `wally.toml` | `OWNER/PROJECT_NAME` |
| `rokit.toml`, `.luaurc`, `selene.toml`, `stylua.toml`, `.styluaignore`, `.gitignore` | Nothing |
| `scripts/install.sh`, `scripts/check.sh` | Nothing. Make them executable (below). On Windows without Git Bash, port them to PowerShell. |
| `src/server/init.server.luau`, `src/client/init.client.luau`, `src/shared/Constants.luau` | Nothing |
| `AGENTS.md` | `GAME_ONE_LINER` with the user's description |
| `CLAUDE.md` | Nothing (it imports `AGENTS.md`) |
| `docs/architecture.md` | The decisions and engine settings tables |
| `.vscode/` | Only if the user uses VS Code |
| `.github/workflows/check.yml` | Only if a technical user accepted CI |

Make the scripts executable with `chmod +x scripts/*.sh`, and with Git also `git add scripts && git update-index --chmod=+x scripts/*.sh` (Windows doesn't record the executable bit otherwise, and CI would fail).

Keep `AGENTS.md` short: only what nearly every agent needs on every task, plus the hard rules. Technical detail belongs in `docs/`.

Don't copy `references/rojo-supervisor.sh` by default. It's a Linux and tmux reference. Offer it only if the user wants agents to manage Rojo in the background, and adapt it to their machine first.

### 6. Install

With the approvals from step 3:

1. **Rokit,** if missing (commands in [references/stack.md](references/stack.md)). You can't restart your own shell, so call it by full path for the rest of the session (`~/.rokit/bin/rokit`, or `%USERPROFILE%\.rokit\bin\rokit.exe` on Windows), or prepend that folder to `PATH` in each command. Tell the user new terminals will pick it up on their own.
2. **Tools and packages:** run `./scripts/install.sh`. It installs the versions pinned in `rokit.toml`, which are known to work together; offer upgrades later, once the project runs.
3. **The Studio plugin:** `rojo plugin install`. If Studio is open, the user restarts it to load the plugin.
4. **Other approved items:** the grill-me skill, the GitHub CLI, editor extensions.

If a step fails, show the error, explain it in one sentence, and fix it before moving on.

### 7. Connect Studio

The user does the Studio steps; you explain each in one line and verify through the Studio MCP server if it's connected (reading properties works even where writing doesn't).

1. Ask the user to create or open a place in Studio, then **publish it to Roblox** (File > Publish to Roblox). Maps and models live in that place, not in Git, and publishing gives it a version history.
2. Start `rojo serve` without blocking your shell (see `roblox-rojo`: in the background, or in the user's own terminal), and ask the user to press **Connect** in the Rojo plugin.
3. If Server Authority was chosen, the user sets Workspace `AuthorityMode` to `Server` in the Properties window.
4. The user selects **Character Controller Library** in Avatar Settings > Movement. If the option isn't there, it may still need the AvatarAbilities beta (File > Beta Features); check the current docs. Load `roblox-character-controller` before writing movement code.
5. The user sets the remaining engine settings in [references/stack.md](references/stack.md#engine-settings).

### 8. Verify

- `./scripts/check.sh` passes with zero errors.
- After the user connects, the `Server` and `Client` scripts appear in Studio and a playtest runs without errors in the output. If you can't see Studio, ask the user to confirm both.

### 9. Commit and hand off

1. Commit everything: `chore: scaffold project`.
2. If GitHub was set up, create the private repository and push.
3. Tell the user in plain language what now exists, how to start syncing (`rojo serve`, then Connect) and how to check code (`./scripts/check.sh`), and what comes next: grill-me to sharpen the design if installed, then the first feature.

## Troubleshooting

**`rokit: command not found` right after installing.** Your shell started before Rokit was installed. Use the full path (`~/.rokit/bin/rokit`) or prepend `~/.rokit/bin` to `PATH`.

**`rokit install` asks whether to trust a tool.** Answer for the user only if they approved that tool in step 3. In CI, `install.sh` passes `--no-trust-check` automatically.

**`wally install` fails with a registry or network error.** Retry once; if it persists, check `wally.toml` for typos in package names (they're lowercase `owner/name@version`).

**`check.sh` reports unknown requires for packages.** Package types weren't exported. Run `./scripts/install.sh` again, which regenerates the sourcemap and runs `wally-package-types`.

**Scripts don't run on Windows.** Bash scripts need Git Bash. Run them from Git Bash, or port them to PowerShell.

**Studio shows no `Server` or `Client` scripts.** The Rojo plugin isn't connected, or it's connected to a different project's server. Check `rojo serve` is running in this folder and reconnect.
