extends Node

signal new_piece()
signal sushi_placed(piece: Piece)
signal placed_sushi_requested
signal added_time(float)
signal added_money(float)
signal current_shape_changed(int)
signal multiplier_changed(float)

signal deliver_tray_animation_end

var pending_sushi_pieces: Array[PieceShape] = []
var final_shapes: Array[PieceShape] = []

var shapes = [
	load("res://piece/one.tres"),
	load("res://piece/bar2.tres"),
	load("res://piece/l_mini.tres"),
	load("res://piece/square.tres"),
]

var current_shape := 2 

func set_current_shape(shape: int):
	current_shape = shape
	current_shape_changed.emit(shape)
	

var money := 0.0
var trays_delivered := 0
var show_first_deliver_incomplete := true
var show_first_how_to_play := true

func add_money(more_money: float):
	money += more_money
	added_money.emit(money)
	
func add_tray():
	trays_delivered += 1

var increase_time := 4.0
var decrease_time := -5.0
var square_value := 1.0
var current_multiplier := 1.0

func restart_game():
	increase_time = 5.0
	decrease_time = -4.0
	square_value = 1.0
	current_multiplier = 1.0
	money = 0.0
	trays_delivered = 0
	pending_sushi_pieces = []
	reset_multiplier()


func reset_multiplier():
	current_multiplier = 1.0
	multiplier_changed.emit(current_multiplier)


func next_multiplier_level():
	current_multiplier = min(current_multiplier + 0.25, 2.5)
	multiplier_changed.emit(current_multiplier)
