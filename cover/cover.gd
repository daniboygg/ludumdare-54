extends Node


signal start_pressed


@onready var slider = $TextureRect/VSlider
@onready var texture_button = $TextureRect/TextureButton

var max_volume_y = 130
var min_volume_y = 457


var handler_image_1 = preload("res://cover/volume_handler.png")
var handler_image_2 = preload("res://cover/volume_handler_2.png")
var handler_image_3 = preload("res://cover/volume_handler_3.png")


func _ready():
	slider.value = 0.5
	slider.value_changed.connect(on_audio_changed)
	texture_button.pressed.connect(on_button_pressed)

func on_audio_changed(value: float):
	if value <= 0.3:
		slider.add_theme_icon_override("grabber", handler_image_1)
		slider.add_theme_icon_override("grabber_highlight", handler_image_1)
	elif value <= 0.6:
		slider.add_theme_icon_override("grabber", handler_image_2)
		slider.add_theme_icon_override("grabber_highlight", handler_image_2)
	else:
		slider.add_theme_icon_override("grabber", handler_image_3)
		slider.add_theme_icon_override("grabber_highlight", handler_image_3)
	
	var bus_index = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))
	

func on_button_pressed():
	start_pressed.emit()
	
