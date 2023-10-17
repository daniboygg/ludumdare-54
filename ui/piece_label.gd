class_name PieceLabel
extends Control


@export var texture: Texture2D

@onready var animation_player = $AnimationPlayer
@onready var texture_rect = $TextureRect


func _ready():
	texture_rect.texture = texture


func select():
	scale = Vector2.ONE * 1.4
	animation_player.play("selected")
	

func deselect():
	scale = Vector2.ONE
	animation_player.play("RESET")
