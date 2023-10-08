extends Node

signal new_ingredient(int)
signal sushi_placed(SushiPiece)
signal placed_sushi_requested
signal added_time(float)

var pending_sushi_pieces: Array[String] = []
