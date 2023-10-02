class_name Notification
extends TextureRect

@export var sushi_images: Array[Texture2D]

@onready var sushi_piece = $SushiPiece


func set_sushi_piece(index: int):
	sushi_piece.texture = sushi_images[index]
