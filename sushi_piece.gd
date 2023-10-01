class_name SushiPiece
extends CharacterBody2D

signal piece_placed

@export var shape_definition: String = "xx"
@export var rows: int = 0
@export var cols: int = 0
@export var left_margin: int = 0
@export var top_margin: int = 0

@onready var animation_player = $AnimationPlayer
@onready var color_rect = $ColorRect
@onready var timer = $Timer


var debug = true

var piece_width := 1
var piece_height := 1

var margin := 0
var is_placed := false

var shape: Array[Vector2i] = []
var is_shaped_defined := false


func _ready():
	draw_piece()
	timer.stop()


func _process(delta):
	var parent_width = cols * Global.CELL_SIZE
	var parent_height = rows * Global.CELL_SIZE
	
	if is_placed:
		return
	
	if timer.is_stopped():
		var movement_vector := get_movement_vector()
		
		if position.x <= left_margin && movement_vector.x == -1:
			movement_vector.x = 0
		if position.x >= (parent_width - Global.CELL_SIZE * piece_width) && movement_vector.x == 1:
			movement_vector.x = 0	
		
		if position.y <= top_margin && movement_vector.y == -1:
			movement_vector.y = 0
		if position.y >= (parent_height - Global.CELL_SIZE * piece_height) && movement_vector.y == 1:
			movement_vector.y = 0
		
		position = position + movement_vector * Global.CELL_SIZE
		timer.start()
	
#	if Input.is_action_just_pressed("ui_rotate"):
#		rotate(PI/2)

	if Input.is_action_just_pressed("ui_toggle_piece"):
		piece_placed.emit()
			
	

func get_movement_vector() -> Vector2:
	var x_movement = Input.get_action_raw_strength("ui_right") - Input.get_action_raw_strength("ui_left")
	var y_movement = Input.get_action_raw_strength("ui_down") - Input.get_action_raw_strength("ui_up")
	return Vector2(x_movement, y_movement)


func place_piece():
	is_placed = true
	draw_piece()

func draw_piece():
	var split = shape_definition.split("|")
	piece_height = len(split)
	
	for child in color_rect.get_children():
		color_rect.remove_child(child)
	
	for row_index in piece_height:
		var row = split[row_index]
		var row_width = len(row)
		if row_width >= piece_width:
			piece_width = row_width
		
		for col_index in range(row_width - 1, -1, -1):
			if row[col_index] == "x":
				
				if not is_shaped_defined:
					shape.append(Vector2i(row_index, col_index))
				
				var shadow = ColorRect.new()
				shadow.custom_minimum_size = Vector2(Global.CELL_SIZE - margin, Global.CELL_SIZE - margin)
				shadow.color = Color(1, 0.369, 0.369).darkened(0.5)
				shadow.position.x = col_index * Global.CELL_SIZE + margin / 2
				shadow.position.y = row_index * Global.CELL_SIZE + margin / 2

				var piece_box = ColorRect.new()
				piece_box.custom_minimum_size = Vector2(Global.CELL_SIZE - margin, Global.CELL_SIZE - margin)
				piece_box.color = Color(1, 0.369, 0.369)
				if not is_placed:
					piece_box.position.x = 10
					piece_box.position.y = -10

				shadow.add_child(piece_box)
				color_rect.add_child(shadow)
				
	
	color_rect.custom_minimum_size = Vector2(Global.CELL_SIZE * piece_width, Global.CELL_SIZE * piece_height)
	color_rect.pivot_offset = color_rect.custom_minimum_size / 2
	color_rect.color.a = 0.05
	if not debug:
		color_rect.color.a = 0
	
	if not is_shaped_defined:
		is_shaped_defined = true
	

func play_wrong_place_animation():
#	var rotation_amount = deg_to_rad(5)
#	var tween = create_tween()
#	tween.tween_property(color_rect, "rotation", rotation_amount, 0.05).set_trans(Tween.TRANS_CUBIC)
#	tween.tween_property(color_rect, "rotation", 0, 0.05).set_trans(Tween.TRANS_CUBIC)
#	tween.tween_property(color_rect, "rotation", -rotation_amount, 0.05).set_trans(Tween.TRANS_CUBIC)
#	tween.tween_property(color_rect, "rotation", 0, 0.05).set_trans(Tween.TRANS_CUBIC)
#	tween.tween_property(color_rect, "rotation", rotation_amount, 0.05).set_trans(Tween.TRANS_CUBIC)
#	tween.tween_property(color_rect, "rotation", 0, 0.05).set_trans(Tween.TRANS_CUBIC)
	
	animation_player.play("wrong_placement")
	
