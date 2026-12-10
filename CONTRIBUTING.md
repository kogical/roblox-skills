# Contributing to Roblox Skills

Issues and pull requests are welcome. Roblox APIs change quickly, so corrections that link to the current [Creator Hub docs](https://create.roblox.com/docs) are the most useful kind.

## Reporting a problem

- **A skill taught your agent something wrong or outdated:** open a [wrong or outdated guidance](https://github.com/kogical/roblox-skills/issues/new?template=wrong-guidance.yml) issue. Quote the line from the skill, or paste the code your agent wrote, and link a source for the correct behavior.
- **Your agent keeps getting something wrong that no skill covers:** open a [skill request](https://github.com/kogical/roblox-skills/issues/new?template=skill-request.yml) with the prompt you used and what the agent did.

## Editing a skill

Each skill is a folder in [`skills/`](skills) with a `SKILL.md` and optional `references/` and `assets/` folders.

- Keep each `SKILL.md` under 500 lines. Move long examples and tables into `references/`.
- Keep the frontmatter `name` equal to the folder name.
- Write a `description` that says what the skill covers and when to use it. Agents pick skills from the description alone.
- Back engine claims with a link to the current Creator Hub docs, release notes or a DevForum announcement.
- Respect the priority order the skills follow: the user's request, then the project's own conventions, then the current Roblox docs, then the skill's defaults. A skill shouldn't push a migration without asking.

## Example code

The `.luau` files under `references/` are examples that agents copy, so they have to be correct. Before opening a pull request, check any you changed:

- They type-check under `luau-lsp` with `LuauSolverV2`.
- They pass `selene`.
- They're formatted with `stylua`, using [`stylua.toml`](stylua.toml).

## Adding or renaming a skill

Also update:

- the skill table in the [README](README.md#skills), and an example prompt if one fits;
- the skill list in [`.github/ISSUE_TEMPLATE/wrong-guidance.yml`](.github/ISSUE_TEMPLATE/wrong-guidance.yml).

Run `npx skills add . --list` from the repo root to confirm the CLI finds it.

## Branding

Logos, banners and colors live in [`docs/branding`](docs/branding), with usage rules in its [README](docs/branding/README.md).

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
