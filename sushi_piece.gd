extends CharacterBody2D

@export var size: String = "xo|xo|xx"

var piece_width := 1
var piece_height := 1

var debug = true
var margin := 0
var is_toggled := false

func _ready():
	draw_piece()


func _process(delta):
	var movement_vector := get_movement_vector()
	
	if position.x <= 0 && movement_vector.x == -1:
		movement_vector.x = 0
	if position.x >= (get_viewport().get_visible_rect().size.x - Global.CELL_SIZE * piece_width) && movement_vector.x == 1:
		movement_vector.x = 0	
	
	if position.y <= 0 && movement_vector.y == -1:
		movement_vector.y = 0
	if position.y >= (get_viewport().get_visible_rect().size.y - Global.CELL_SIZE * piece_height) && movement_vector.y == 1:
		movement_vector.y = 0
	
	position = position + movement_vector * Global.CELL_SIZE
	
#	if Input.is_action_just_pressed("ui_rotate"):
#		rotate(PI/2)

	if Input.is_action_just_pressed("ui_toggle_piece"):
		is_toggled = not is_toggled
		draw_piece()
	

func get_movement_vector() -> Vector2:
	var x_movement = Input.get_action_raw_strength("ui_right") - Input.get_action_raw_strength("ui_left")
	var y_movement = Input.get_action_raw_strength("ui_down") - Input.get_action_raw_strength("ui_up")
	return Vector2(x_movement, y_movement)


func draw_piece():
	var split = size.split("|")
	piece_height = len(split)
	
	for child in get_children():
		if child is ColorRect:
			remove_child(child)
	
	for row_index in piece_height:
		var row = split[row_index]
		var row_width = len(row)
		if row_width >= piece_width:
			piece_width = row_width
		
		for col_index in range(row_width - 1, -1, -1):
			if row[col_index] == "x":
				var shadow = ColorRect.new()
				shadow.custom_minimum_size = Vector2(Global.CELL_SIZE - margin, Global.CELL_SIZE - margin)
				shadow.color = Color(1, 0.369, 0.369).darkened(0.5)
				shadow.position.x = col_index * Global.CELL_SIZE + margin / 2
				shadow.position.y = row_index * Global.CELL_SIZE + margin / 2
				
				var rect = ColorRect.new()
				rect.custom_minimum_size = Vector2(Global.CELL_SIZE - margin, Global.CELL_SIZE - margin)
				rect.color = Color(1, 0.369, 0.369)
				if not is_toggled:
					rect.position.x = 10
					rect.position.y = -10
				
				shadow.add_child(rect)
				add_child(shadow)
				
	if debug:
		var rect = ColorRect.new()
		rect.custom_minimum_size = Vector2(Global.CELL_SIZE * piece_width, Global.CELL_SIZE * piece_height)
		rect.color.a = 0.05
		add_child(rect)
