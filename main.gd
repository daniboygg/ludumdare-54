extends Node

@onready var new_ingredient_manager: NewIngredientManager = $NewIngredientManager
@onready var arena_time_manager: ArenaTimeManager = $ArenaTimeManager
@onready var grid_container: Node2D = $GridContainer
@onready var grid: Grid = $GridContainer/Grid
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var grid_scene = preload("res://grid/grid.tscn")


func _ready():
	arena_time_manager.timeout.connect(on_timeout)
	Global.placed_sushi_requested.connect(on_placed_sushi_requested)
	grid.delivered_tray.connect(on_delivered_tray)
	
	animation_player.animation_finished.connect(on_animation_finished)
	
	new_ingredient_manager.rows = grid.rows
	new_ingredient_manager.cols = grid.cols


func _process(delta):
	if Input.is_action_just_pressed("ui_create_ingredient"):
		Global.new_piece.emit(randi_range(0, len(Global.shapes) - 1))
	
	
func on_timeout():
	print("End of game")


func on_delivered_tray():
	animation_player.play("deliver_tray")
	
	
func on_animation_finished(name):
	if name == "deliver_tray":
		Global.deliver_tray_animation_end.emit()
		animation_player.play("new_tray")
		
	if name == "new_tray":
		pass
		


func on_placed_sushi_requested():
	var more_time := 10.0
	arena_time_manager.add_time(more_time)
	Global.added_time.emit(more_time)
	
