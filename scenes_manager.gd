extends Node

@onready var cover = $Cover

var main_scene = preload("res://main.tscn")

func _ready():
	cover.start_pressed.connect(on_start_pressed)
	
	
func on_start_pressed():
	get_tree().change_scene_to_file("res://main.tscn")
