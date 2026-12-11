# Setup Wizard

Walk the user through setup like an installer wizard: **three short messages**, each with plain explanations, a recommendation, and an easy way to accept it. Skip anything the user already answered; if they answered everything up front, go straight to the step 3 review.

Start with one line saying setup comes first (a few minutes), then the game itself.

## How to explain choices

- **Two or three sentences per choice.** Describe what changes for the player or the creator, not how it works inside.
- **Lead with the real-world effect.** "Blocks speed and fly hacks" beats "runs the simulation on the server with client prediction".
- **State the cost plainly**, in the same terms.
- **Recommend one option** and make accepting it a one-word answer ("yes", "ok", "your pick").
- **"I don't know" is a valid answer.** Use the default listed for that choice and say which you picked.

## Message 1: The game

> What's the game, in a sentence or two? And do you already have anything to bring in, like a place you built in Studio, Toolbox models, or scripts from a tutorial?
>
> I'll pick the behind-the-scenes tools for you. If you already have favorites, tell me and I'll use those instead.

- The description goes into `AGENTS.md` and shapes the recommendations below. Derive `PROJECT_NAME` from it (see SKILL.md step 2).
- **Default for existing work:** nothing. If they bring older scripts or Toolbox kits, find out what before message 2, since those are what Server Authority can break. Never delete or overwrite what they bring.
- **Tool preferences:** only go through `stack.md` category by category if the user sounds technical or asks. If they name tools, use them and fill the rest with defaults.

## Message 2: Server Authority (always ask)

Tailor the recommendation to the game (see the table in `roblox-server-authority`):

> **Server Authority** stops most speed, fly, jump and teleport hacks, and keeps fast movement feeling instant. The catch: some older scripts, tutorials and Toolbox kits stop working with it on.

- Competitive, PvP or fast action: "I recommend turning it on."
- Casual (obby, tycoon, hangout, story): "It's optional for this kind of game. It still blocks movement cheats, but gives older kits more chances to break."
- **Default if the user doesn't know:** on for competitive, PvP or fast action games starting from scratch; off for casual games and whenever they bring Toolbox kits or older scripts. It also turns on `StreamingEnabled`, which breaks kits that expect the whole map on the client, and it can be switched on later once those are fixed.
- If they bring a lot of older code or kits, mention once that those may need fixing, then follow their choice.
- Record the choice in `docs/architecture.md`. The user sets it in Studio later (SKILL.md step 7).

## Message 3: Platforms and backups (always ask)

> **Platforms:** who should be able to play: phones, PC, consoles? Most Roblox players are on phones, so I recommend all three. It mostly affects how much work goes into touch and controller support.
>
> **Backups:** (the Git pitch from [git-and-github.md](git-and-github.md))
>
> **Planning (optional):** before we write game code, I can grill you with questions about the game until the plan is solid: what players do in the first five minutes, why they come back, what could go wrong. It catches design problems while they're still free to fix. Want the `grill-me` skill for that?

- **Platforms default:** all three. `roblox-ui-guidelines` and `roblox-input` cover the details.
- **Git default if the user doesn't know:** yes, with a private GitHub repository.
- **grill-me default:** yes. It needs Node.js (`npx`); add Node to the install list if it's missing, or skip grill-me if the user declines. Install with `npx skills add mattpocock/skills --skill grill-me grilling` (`grill-me` uses `grilling`, so install both). Run it after the scaffold, before the first gameplay feature.

All installs these answers imply go into the single step 3 approval.

## Decided without asking

Don't ask about these, but list them in the step 3 review so the user can object:

- **Character Controller Library.** Roblox's newer system for character movement, which makes sprinting, dashing and other moves much easier to add and tune. If the user brought code that relies on old `Humanoid` movement, flag that it may need changes.
- **Input Action System** for controls, so every action works on keyboard, controller and touch from the start.
- **New avatar joints.** Characters use Roblox's new joint system from day one, so the game doesn't break when it becomes mandatory.
- **The Audio API** for sound, which gives sound effects realistic echo and muffling through walls.
- The rest of the engine settings in `stack.md`, and every tool the user didn't override.
