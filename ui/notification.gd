class_name Notification
extends TextureRect

@export var sushi_images: Array[Texture2D]

@onready var sushi_piece = $SushiPiece

var index := 0

func set_sushi_piece(index: int):
	self.index = index
	sushi_piece.texture = sushi_images[self.index]
	
