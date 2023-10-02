extends Node

@onready var arena_time_manager = $ArenaTimeManager


func _ready():
	arena_time_manager.timeout.connect(on_timeout)


func _process(delta):
	if Input.is_action_just_pressed("ui_create_ingredient"):
		Global.new_ingredient.emit(null)
	
	
func on_timeout():
	print("End of game")
