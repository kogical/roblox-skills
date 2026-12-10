--!strict
-- Example: a client PlayerDataStore that Blink events feed into a Fusion 0.3 scope.
-- Client only. UI components read the exposed state objects and never touch networking.

const Fusion = require("@game/ReplicatedStorage/Packages/Fusion")

export type PlayerState = {
	read coins: number,
	read roundsPlayed: number,
	read tutorialFlags: number,
}

-- The subset of the generated Blink client module this store depends on.
export type BlinkEvent<T> = {
	read on: (listener: (data: T) -> ()) -> () -> (),
}

export type PlayerDataNet = {
	read PlayerStateLoaded: BlinkEvent<PlayerState>,
	read CoinsChanged: BlinkEvent<number>,
}

export type PlayerDataStore = {
	read coins: Fusion.StateObject<number>,
	read roundsPlayed: Fusion.StateObject<number>,
	read tutorialFlags: Fusion.StateObject<number>,
	read destroy: () -> (),
}

const module = {}

function module.create(net: PlayerDataNet): PlayerDataStore
	const scope = Fusion.scoped(Fusion)

	const coins = scope:Value(0)
	const roundsPlayed = scope:Value(0)
	const tutorialFlags = scope:Value(0)

	table.insert(
		scope,
		net.PlayerStateLoaded.on(function(state: PlayerState)
			coins:set(state.coins)
			roundsPlayed:set(state.roundsPlayed)
			tutorialFlags:set(state.tutorialFlags)
		end)
	)

	table.insert(
		scope,
		net.CoinsChanged.on(function(newCoins: number)
			coins:set(newCoins)
		end)
	)

	return {
		coins = coins,
		roundsPlayed = roundsPlayed,
		tutorialFlags = tutorialFlags,
		destroy = function()
			scope:doCleanup()
		end,
	}
end

return module
