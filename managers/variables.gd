extends Node

@onready var game := Game.new()
@onready var settings := Settings.obtain()

var my_team: String

var wins_leaderboard_handle: int
var leaderboard_positions_moved_last_game: int

var move_counter: int = 0

var game_time: int = 0
