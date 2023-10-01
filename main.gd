extends Node

@onready var arena_time_manager = $ArenaTimeManager


func _ready():
	arena_time_manager.timeout.connect(on_timeout)
	
	
func on_timeout():
	print("End of game")
