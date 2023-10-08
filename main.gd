extends Node

@onready var new_ingredient_manager: NewIngredientManager = $NewIngredientManager
@onready var arena_time_manager = $ArenaTimeManager
@onready var grid: Grid = $GridContainer/Grid
@onready var animation_player = $AnimationPlayer


func _ready():
	arena_time_manager.timeout.connect(on_timeout)
	Global.placed_sushi_requested.connect(on_placed_sushi_requested)
	grid.tray_full.connect(on_tray_full)
	
	new_ingredient_manager.rows = grid.rows
	new_ingredient_manager.cols = grid.cols


func _process(delta):
	if Input.is_action_just_pressed("ui_create_ingredient"):
		Global.new_piece.emit(randi_range(0, len(Global.shapes) - 1))
	
	
func on_timeout():
	print("End of game")


func on_tray_full():
	animation_player.play("deliver_tray")


func on_placed_sushi_requested():
	var more_time := 10.0
	arena_time_manager.add_time(more_time)
	Global.added_time.emit(more_time)
	
