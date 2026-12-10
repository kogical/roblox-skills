# Git and GitHub

## For a non-technical user: make the case

Try hard to convince them, once and clearly. If they still say no, accept it, record "no version control" in `docs/architecture.md`, and don't bring it up again unless you are about to do something risky (a large refactor, deleting files).

Template for the pitch (keep it to about three sentences):

> I strongly recommend backing the project up with **Git and GitHub** (free, private, about ten minutes once). If your drive dies, or I make a mistake that breaks lots of files at once, we can get everything back in seconds; without it, some of that is gone for good. The setup we're about to build is also fiddly to recreate from memory. Should we set it up?

## Setting it up

Pick the path that fits the user. Installs and global settings below go into the single step 3 approval.

1. **Install Git** if `git --version` fails. Windows: the installer from git-scm.com (it also provides Git Bash, which runs the scaffold's `.sh` scripts). macOS: `xcode-select --install` or Homebrew. Linux: the system package manager.
2. **Create the repository** with `git init -b main` (older Git defaults to `master`, and the CI workflow runs on `main`).
3. **Set identity** if `git config user.name` is empty. Ask which name and email to use (GitHub's private noreply address works). Set it for this repository only (`git config user.name ...`) unless the user approves changing it for every repository (`--global`).
4. **Create a GitHub account** if they don't have one. They do this in the browser; never handle their password.
5. **Install the GitHub CLI** (`gh`) if missing, from cli.github.com or the system package manager. If the user prefers a graphical app, GitHub Desktop works too.
6. **Sign in:** `gh auth login` is interactive, so ask the user to run it in their own terminal and tell you when it's done. Check with `gh auth status`.
7. **Create a private repository** and push after the first commit: `gh repo create PROJECT_NAME --private --source . --push`.

## Habits to set up

- Commit after each working change, with a short message saying what changed.
- `.gitignore` already excludes generated files, place files and `.env` files. Never commit API keys or Open Cloud keys.
- The place file is not in Git. Remind the user to publish the place in Studio regularly (File > Publish to Roblox), which keeps Roblox's own version history of maps and models.

## For a technical user: offer CI

Offer this, don't require it:

> Want a GitHub Actions check? On every push or pull request it installs the toolchain and runs `./scripts/check.sh`, so type errors and lint failures can't land on `main` unnoticed.

If yes, copy `assets/.github/workflows/check.yml`. It uses `CompeyDev/setup-rokit` to install the tools from `rokit.toml`.
