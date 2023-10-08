extends Node

@onready var new_ingredient_manager: NewIngredientManager = $NewIngredientManager
@onready var arena_time_manager = $ArenaTimeManager
@onready var grid_container: Node2D = $GridContainer
@onready var grid: Grid = $GridContainer/Grid
@onready var animation_player = $AnimationPlayer

var grid_scene = preload("res://grid/grid.tscn")


func _ready():
	arena_time_manager.timeout.connect(on_timeout)
	Global.placed_sushi_requested.connect(on_placed_sushi_requested)
	grid.deliver_tray.connect(on_deliver_tray)
	
	animation_player.animation_finished.connect(on_animation_finished)
	
	new_ingredient_manager.rows = grid.rows
	new_ingredient_manager.cols = grid.cols


func _process(delta):
	if Input.is_action_just_pressed("ui_create_ingredient"):
		Global.new_piece.emit(randi_range(0, len(Global.shapes) - 1))
	
	
func on_timeout():
	print("End of game")


func on_deliver_tray():
	animation_player.play("deliver_tray")
	
func on_animation_finished(name):
	if name == "deliver_tray":
		var old_grid := grid
		var new_grid := grid_scene.instantiate() as Grid
		grid_container.add_child(new_grid)
		new_grid.position = Vector2(8, 8)
		new_grid.rows = old_grid.rows
		new_grid.cols = old_grid.cols
		
		var more_money := 0.0
		for row in grid.rows:
			for col in grid.cols:
				if grid.occupation_matrix[row][col]:
					more_money += 0.2
		Global.added_money.emit(more_money)
		
		var new_piece := old_grid.piece.duplicate() as Piece
		new_grid.add_child(new_piece)
		new_piece.show()
		new_grid.piece = new_piece
		
		old_grid.queue_free()


func on_placed_sushi_requested():
	var more_time := 10.0
	arena_time_manager.add_time(more_time)
	Global.added_time.emit(more_time)
	
