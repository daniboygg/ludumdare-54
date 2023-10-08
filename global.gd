extends Node

signal new_piece()
signal sushi_placed(piece: Piece)
signal placed_sushi_requested
signal added_time(float)

var pending_sushi_pieces: Array[PieceShape] = []

var shapes = [
	load("res://piece/one.tres"),
	load("res://piece/bar2.tres"),
	load("res://piece/l_mini.tres"),
	load("res://piece/square.tres"),
]
