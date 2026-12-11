---
name: roblox-audio
description: >-
  Sound in Roblox with the Audio API (AudioPlayer, AudioEmitter, AudioListener,
  AudioDeviceOutput, Wire, AudioFader and effects) instead of Sound, SoundGroup
  and SoundEffect: building audio graphs at runtime from code, 2D and 3D sound,
  volume buses, effects, voice and character sounds. Use when adding or changing
  music, sound effects, UI sounds, ambience, voice chat or text-to-speech, or
  when the user says "add a sound", "play music", "volume settings" or "I can't
  hear anything".
license: MIT
metadata:
  author: kogical
  version: "1.0.0"
---

# Roblox Audio

Use the **Audio API** for new audio. `Sound`, `SoundGroup` and `SoundEffect` aren't deprecated, but Roblox discourages them for new work: they get no acoustic simulation, one `Sound` can only play from one place, and voice and effects can't share a mix with them. Look up exact properties in the current docs (`create.roblox.com/docs/audio/objects`); this skill covers the choices.

These are defaults that fill gaps. If the project already does audio differently, the user asks for something else, or the current docs show a better way, follow that. Don't rewrite working `Sound` code during an unrelated task; offer the migration instead.

## The model

Audio objects are like real audio gear connected by cables:

| Role | Objects |
| :--- | :--- |
| Produce a stream | `AudioPlayer` (an asset), `AudioDeviceInput` (a player's microphone), `AudioTextToSpeech` |
| Change a stream | `AudioFader` (volume), `AudioEqualizer`, `AudioReverb`, `AudioCompressor`, `AudioPitchShifter` and the other effects |
| Carry a stream | `Wire` (`SourceInstance` to `TargetInstance`) |
| Place it in 3D | `AudioEmitter` (a virtual speaker on a part or attachment) and `AudioListener` (a virtual microphone) |
| Play it to the player | `AudioDeviceOutput` |

- **2D** (music, UI): `AudioPlayer` → `Wire` → `AudioDeviceOutput`.
- **3D** (world sounds): `AudioPlayer` → `Wire` → `AudioEmitter` … `AudioListener` → `Wire` → `AudioDeviceOutput`. Setting `SoundService.DefaultListenerLocation` to `Camera` or `Character` creates the listener and its output for you.
- Nothing plays unless every wire is connected. `Wire.Connected` tells you whether it is.

## Build the graph at runtime, in code

Create players, wires, faders and effects from scripts instead of placing them in Studio.

| Placed in Studio | Built at runtime |
| :--- | :--- |
| Lives in the place file, outside version control, where nobody reviews it | Lives in code: diffable, reviewable, recoverable |
| Wiring hides in `SourceInstance`/`TargetInstance` properties you have to click through to see | One helper wires every sound the same way, so a missing wire is a code bug you can find |
| Every copy of a prefab carries its own players and effects | Shared buses and effects are created once; prefabs only carry an `AudioEmitter` (or nothing) |
| Volume settings mean hunting down each object | Settings change one `AudioFader` per category |

Keep the data in code too: one config module mapping names to asset IDs and defaults (`Footstep = { asset = "rbxassetid://…", volume = 0.6 }`). Emitters can still be placed on parts in Studio when position is all they carry.

## Do this, not that

| Instead of | Do |
| :--- | :--- |
| A `Sound` inside a part | An `AudioPlayer` wired to an `AudioEmitter` on that part |
| `SoundGroup`s for music, effects and UI volume | One `AudioFader` per category, wired to the output; volume sliders set its `Volume`. 3D sounds reach it through a per-category `AudioListener` whose `AudioInteractionGroup` matches their emitters'. |
| `SoundEffect` children (`ReverbSoundEffect`, `EqualizerSoundEffect`) | Effect instances wired in a chain. Order matters, and one effect can process many players. |
| `RollOffMinDistance` / `RollOffMaxDistance` | `AudioEmitter.DistanceAttenuationMode` with `DistanceAttenuationBounds`, or a custom curve with `SetDistanceAttenuation` |
| A duplicate `Sound` per speaker (a PA system, a radio in every car) | One `AudioPlayer` wired to many emitters |
| `AudioPlayer.AssetId` | `AudioPlayer.Asset` (`AssetId` is deprecated) |
| `Instance.new` and `Destroy` on every gunshot or footstep | A small pool of players per sound, reused; vary `PlaybackSpeed` slightly so repeats don't sound robotic |
| Sounds only the right listener should hear, separated by parenting tricks | `AudioInteractionGroup` on emitters and listeners (team radio, a ghost only one player hears) |

## Where it runs

- **UI and personal feedback** (clicks, hit markers, your own footsteps): create and play on that player's client.
- **World events everyone hears** (an explosion, a door): the server sends the event, and each client plays it locally. This keeps the server out of the audio mix and works with streaming. Check the docs before relying on server-side playback replicating.
- **Voice chat**: `VoiceChatService.UseAudioApi = Enabled` routes voice through the same objects, so voice can get effects and acoustic simulation.

## Project settings

These are Studio properties. Ask before changing them in an existing game, since they change how everything sounds; in a new project, the user sets them in the Properties window and you verify.

- `SoundService.DefaultListenerLocation`: `Camera` or `Character` (with `None`, your code must create the listener).
- `SoundService.CharacterSoundsUseNewApi = Enabled`: default character sounds (footsteps, jumping) use the Audio API.
- `SoundService.AcousticSimulationEnabled`: walls muffle and rooms echo. It also needs enabling on emitters and listeners.

## When you can't hear anything

Check in this order: a listener exists (`DefaultListenerLocation`), every `Wire` reports `Connected`, `AudioPlayer.IsReady` is true (the asset loaded and the place has permission to use it), volumes and faders aren't at `0`, and the emitter and listener share an `AudioInteractionGroup`.

## Example

[references/audio-graph.luau](references/audio-graph.luau): a client module that builds category buses and plays pooled 2D and 3D sounds from a config table.
