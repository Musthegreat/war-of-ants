extends Node

signal game_state_changed(new_state: GAME_STATES)

@onready var game := Game.new()
@onready var settings := Settings.obtain()

enum GAME_STATES {
	NOT_IN_LOBBY,
	IN_LOBBY,
	GAME_STARTED,
	GAME_OVER
}

var curr_game_state: GAME_STATES = GAME_STATES.NOT_IN_LOBBY: set = changed_game_state
var my_team: String
var wins_leaderboard_handle: int
var leaderboard_positions_moved_last_game: int
var move_counter: int = 0
var game_time: int = 0

var players_in_lobby: Array

func changed_game_state(new_game_state: GAME_STATES) -> void:
	curr_game_state = new_game_state
	game_state_changed.emit(new_game_state)
