extends Node

@onready var cover = $Cover

var main_scene = preload("res://main.tscn")

func _ready():
	cover.start_pressed.connect(on_start_pressed)
	
	
func on_start_pressed():
	var bus_index = AudioServer.get_bus_index("music")
	var volume = AudioServer.get_bus_volume_db(bus_index)
	AudioServer.set_bus_volume_db(bus_index, volume - 18)
	
	remove_child(cover)
	add_child(main_scene.instantiate())
