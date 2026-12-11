--!strict
-- Example: a client audio module that builds its graph at runtime.
-- One AudioFader per category acts as a volume bus for both 2D and 3D sounds;
-- 2D sounds are pooled per name.
-- Adapt names, categories and pool sizes to the game.

const SoundService = game:GetService("SoundService")
const Workspace = game:GetService("Workspace")

export type Category = "Music" | "Effects" | "Interface"

type SoundConfig = {
	read asset: string,
	read category: Category,
	read volume: number,
	read pitchVariation: number?,
	read poolSize: number?,
}

const SOUNDS: { [string]: SoundConfig } = {
	ButtonPress = {
		asset = "rbxassetid://0",
		category = "Interface",
		volume = 0.4,
		pitchVariation = 0.05,
	},
	Footstep = {
		asset = "rbxassetid://0",
		category = "Effects",
		volume = 0.6,
		pitchVariation = 0.1,
		poolSize = 4,
	},
	LobbyTheme = { asset = "rbxassetid://0", category = "Music", volume = 0.5 },
}

const DEFAULT_POOL_SIZE = 2

type Pool = {
	players: { AudioPlayer },
	nextIndex: number,
}

const audioRoot = Instance.new("Folder")
audioRoot.Name = "AudioGraph"

const buses: { [Category]: AudioFader } = {}
const pools: { [string]: Pool } = {}
local output: AudioDeviceOutput? = nil

const function wire(source: Instance, target: Instance, parent: Instance)
	const connection = Instance.new("Wire")
	connection.SourceInstance = source
	connection.TargetInstance = target
	connection.Parent = parent
end

const function getBus(category: Category): AudioFader
	const existing = buses[category]
	if existing then
		return existing
	end
	assert(output, "AudioGraph.init() must run before playing sounds")
	const fader = Instance.new("AudioFader")
	fader.Name = category
	fader.Parent = audioRoot
	wire(fader, output, fader)

	-- 3D sounds reach the bus through a listener on the camera that only hears
	-- emitters in this category's interaction group. The default listener has no
	-- group, so it doesn't hear them too.
	const listener = Instance.new("AudioListener")
	listener.Name = `{category}Listener`
	listener.AudioInteractionGroup = category
	listener.Parent = Workspace.CurrentCamera
	wire(listener, fader, listener)

	buses[category] = fader
	return fader
end

const function getPool(name: string): Pool
	const existing = pools[name]
	if existing then
		return existing
	end
	const config = SOUNDS[name]
	assert(config, `Unknown sound "{name}"`)
	const bus = getBus(config.category)
	const pool: Pool = { players = {}, nextIndex = 1 }
	for index = 1, config.poolSize or DEFAULT_POOL_SIZE do
		const player = Instance.new("AudioPlayer")
		player.Name = `{name}{index}`
		player.Asset = config.asset
		player.Volume = config.volume
		player.Parent = audioRoot
		wire(player, bus, player)
		table.insert(pool.players, player)
	end
	pools[name] = pool
	return pool
end

const function nextPlayer(name: string): (AudioPlayer, SoundConfig)
	const pool = getPool(name)
	const player = pool.players[pool.nextIndex]
	pool.nextIndex = pool.nextIndex % #pool.players + 1
	return player, SOUNDS[name]
end

const AudioGraph = {}

function AudioGraph.init()
	const deviceOutput = Instance.new("AudioDeviceOutput")
	deviceOutput.Parent = audioRoot
	output = deviceOutput
	audioRoot.Parent = SoundService
end

-- 2D: plays straight to the player's speakers through its category bus.
function AudioGraph.play(name: string)
	const player, config = nextPlayer(name)
	const variation = config.pitchVariation or 0
	player.PlaybackSpeed = 1 + (math.random() * 2 - 1) * variation
	player:Stop()
	player:Play()
end

-- 3D: plays from a part or attachment through the category bus, so
-- setCategoryVolume applies to it. Each source keeps one emitter and one player
-- per sound name, created on first use and reused afterwards.
function AudioGraph.playAt(name: string, source: BasePart | Attachment)
	const config = SOUNDS[name]
	assert(config, `Unknown sound "{name}"`)
	getBus(config.category)

	-- Direct children only: a recursive search could pick up another source's player.
	local emitter = source:FindFirstChild(`{name}Emitter`) :: AudioEmitter?
	if not emitter then
		const newEmitter = Instance.new("AudioEmitter")
		newEmitter.Name = `{name}Emitter`
		newEmitter.AudioInteractionGroup = config.category
		newEmitter.Parent = source
		emitter = newEmitter
	end
	const audioEmitter = emitter :: AudioEmitter

	local player = audioEmitter:FindFirstChild(`{name}Player`) :: AudioPlayer?
	if not player then
		const newPlayer = Instance.new("AudioPlayer")
		newPlayer.Name = `{name}Player`
		newPlayer.Asset = config.asset
		newPlayer.Volume = config.volume
		newPlayer.Parent = audioEmitter
		wire(newPlayer, audioEmitter, newPlayer)
		player = newPlayer
	end
	const audioPlayer = player :: AudioPlayer
	const variation = config.pitchVariation or 0
	audioPlayer.PlaybackSpeed = 1 + (math.random() * 2 - 1) * variation
	audioPlayer:Stop()
	audioPlayer:Play()
end

-- Volume settings change one fader per category.
function AudioGraph.setCategoryVolume(category: Category, volume: number)
	getBus(category).Volume = math.clamp(volume, 0, 1)
end

return AudioGraph
