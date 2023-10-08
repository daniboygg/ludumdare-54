class_name NewIngredientManager
extends Node

@export var timeout_seconds: float = 5

@onready var timer = $Timer

var rows: int
var cols: int


func _ready():
	timer.wait_time = timeout_seconds
	timer.timeout.connect(on_timeout)
	timer.start()
	
	
func generate_play():
	var grid = []
	for row in rows:
		var row_grid = []
		for col in cols:
			row_grid.append(false)
		grid.append(row_grid)
	
	
func on_timeout():
	var new_index = randi_range(0, len(Global.shapes) - 1)
	Global.pending_sushi_pieces.append(Global.shapes[new_index])

	Global.new_piece.emit(new_index)
	timer.start()
