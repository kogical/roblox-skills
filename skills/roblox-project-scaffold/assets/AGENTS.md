# AGENTS.md

GAME_ONE_LINER

Built with strict Luau, Rojo and Wally. Technical details live in [docs/architecture.md](docs/architecture.md); read it before changing code.

## Rules

1. **Explain in plain language.** The owner of this project may not be a programmer. Say what you changed and why without jargon, and ask before any decision that changes how the game plays or looks.
2. **Never install tools or packages without approval.** That includes Rokit tools, Wally packages, editor extensions and Studio plugins. Ask first and say what each one is for.
3. **Code lives in files, not in Studio.** Edit `.luau` files in `src/`; Rojo syncs them into Studio. Never edit scripts inside Studio or through a Studio MCP server; those edits are lost on the next sync.
4. **Run `./scripts/check.sh` before saying you're done.** It must finish with no type, lint or format errors.
5. **Respect earlier decisions.** The choices recorded in `docs/architecture.md` were made with the owner. Don't swap tools, libraries or settings without asking.
6. **Protect the history.** Commit working changes in small steps with clear messages. Never force-push, rewrite history, delete branches or run other destructive Git commands without explicit approval. Never commit secrets such as API keys.
