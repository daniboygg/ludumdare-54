extends Node

@onready var arena_time_manager = $ArenaTimeManager
@onready var sushi_tray = $SushiTray


func _ready():
	arena_time_manager.timeout.connect(on_timeout)
	Global.placed_sushi_requested.connect(on_placed_sushi_requested)


func _process(delta):
	if Input.is_action_just_pressed("ui_create_ingredient"):
		Global.new_ingredient.emit(null)
	
	
func on_timeout():
	print("End of game")


func on_placed_sushi_requested():
	var more_time := 10.0
	arena_time_manager.add_time(more_time)
	Global.added_time.emit(more_time)
	
