extends Node

signal new_piece(shape_index: int)
signal sushi_placed(SushiPiece)
signal placed_sushi_requested
signal added_time(float)

var pending_sushi_pieces: Array[PieceShape] = []

var shapes = [
	load("res://piece/one.tres"),
	load("res://piece/bar2.tres"),
	load("res://piece/l_mini.tres"),
	load("res://piece/square.tres"),
]
