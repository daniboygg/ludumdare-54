class_name SushiPiece
extends CharacterBody2D

signal piece_placed

@export var shape_definition: String = "xx"
@export var rows: int = 0
@export var cols: int = 0
@export var left_margin: int = 0
@export var top_margin: int = 0
@export var images: Array[Texture2D]

@onready var animation_player = $AnimationPlayer
@onready var color_rect = $ColorRect
@onready var shadow_layer = $ColorRect/ShadowLayer
@onready var over_layer = $ColorRect/OverLayer
@onready var sushi_layer = $ColorRect/SushiLayer
@onready var timer = $Timer
@onready var sprite_2d = $ColorRect/SushiLayer/Sprite2D

var debug = false

var margin := 0
var shadow_margin := 10
var is_placed := false

var shape: Array = []  # array of arrays true if cell occupied


func _ready():
	create_sushi_piece()
	if debug:
		print_piece(shape)
	draw_piece()
	timer.stop()


func _process(delta):
	var parent_width = cols * Global.CELL_SIZE
	var parent_height = rows * Global.CELL_SIZE
	
	if is_placed:
		return
	
	if timer.is_stopped():
		var movement_vector := get_movement_vector()
		
		if round(position.x) <= left_margin && movement_vector.x == -1:
			movement_vector.x = 0
		if position.x >= (parent_width - Global.CELL_SIZE * piece_width()) && movement_vector.x == 1:
			movement_vector.x = 0	
		
		if round(position.y) <= top_margin && movement_vector.y == -1:
			movement_vector.y = 0
		if position.y >= (parent_height - Global.CELL_SIZE * piece_height()) && movement_vector.y == 1:
			movement_vector.y = 0
		
		position = position + movement_vector * Global.CELL_SIZE
		timer.start()
	
	if Input.is_action_just_pressed("ui_toggle_piece"):
		piece_placed.emit()
			
	if Input.is_action_just_pressed("ui_rotate"):
		rotate_piece()
		
	if Input.is_action_just_pressed("ui_change_piece"):
		var index = Global.SUSHI_SHAPES.find(shape_definition)
		if index == -1:
			return
		shape_definition = Global.SUSHI_SHAPES[(index + 1) % len(Global.SUSHI_SHAPES)] 
		create_sushi_piece()
		draw_piece()


func create_sushi_piece():
	shape = []
	var split = shape_definition.split("|")
	for row_index in len(split):
		var row = split[row_index]
		var row_shape = []
		for col_index in len(row):
			row_shape.append(row[col_index] == "x")
		shape.append(row_shape)
	sushi_layer.rotation = 0

func get_movement_vector() -> Vector2:
	var x_movement = Input.get_action_raw_strength("ui_right") - Input.get_action_raw_strength("ui_left")
	var y_movement = Input.get_action_raw_strength("ui_down") - Input.get_action_raw_strength("ui_up")
	return Vector2(x_movement, y_movement)


func rotate_piece():
	if debug:
		print("** Rotating piece")
	
	var new_shape = []
	var margin = 0
	if not is_placed:
		margin = shadow_margin
		
	match shape_definition:
		Global.SUSHI_SHAPES[0], Global.SUSHI_SHAPES[3]:
			return
		Global.SUSHI_SHAPES[1]:
			# hack to make 2 horizontal shapes to 2 vertical shape
			if len(shape) == 1:
				# to vertical
				new_shape.append([shape[0][0]])
				new_shape.append([shape[0][1]])
				sushi_layer.position.x = Global.CELL_SIZE 
				sushi_layer.position.y = -margin * 2
				sushi_layer.rotation = PI / 2
			elif len(shape) == 2:
				new_shape.append([shape[0][0], shape[1][0]])
				sushi_layer.position.x = 0
				sushi_layer.position.y = 0
				sushi_layer.rotation = 0
		Global.SUSHI_SHAPES[2]:
			for row in len(shape):
				var row_shape = []
				for col in len(shape[row]):
					row_shape.append(shape[len(shape) - 1 - col][row])
				new_shape.append(row_shape)
			sushi_layer.rotation += PI / 2
		_:
			push_error("Not implemented shape for sushi piece")	
	
	if debug:
		print_piece(new_shape)
	shape = new_shape
	draw_piece()
	

func print_piece(shape: Array):
	print("** Piece")
	for row in len(shape):
		var row_str = ""
		for col in len(shape[row]):
			row_str +=  "x" if shape[row][col] else "o"
		print(row_str)
	print()


func place_piece():
	is_placed = true
	draw_piece()
	
func unplace_piece():
	is_placed = false
	draw_piece()

func draw_piece():
	for child in shadow_layer.get_children():
		shadow_layer.remove_child(child)
	for child in over_layer.get_children():
		over_layer.remove_child(child)

	for row_index in len(shape):
		for col_index in range(len(shape[row_index])):
			if shape[row_index][col_index]:
				var shadow = ColorRect.new()
				shadow.custom_minimum_size = Vector2(Global.CELL_SIZE - margin, Global.CELL_SIZE - margin)
				shadow.color = Color.SANDY_BROWN.darkened(0.4)
				shadow.color.a = 0.8
				shadow.position.x = col_index * Global.CELL_SIZE + margin / 2
				shadow.position.y = row_index * Global.CELL_SIZE + margin / 2
				shadow_layer.add_child(shadow)

				var piece_box = ColorRect.new()
				piece_box.custom_minimum_size = Vector2(Global.CELL_SIZE - margin, Global.CELL_SIZE - margin)
				piece_box.position.x = col_index * Global.CELL_SIZE + margin / 2
				piece_box.position.y = row_index * Global.CELL_SIZE + margin / 2
				piece_box.color = Color.SANDY_BROWN.darkened(0.4)
				piece_box.color.a = 0.8
				if not is_placed:
					piece_box.color = Color.ROSY_BROWN
					piece_box.color.a = 0.4
					piece_box.position.x += shadow_margin
					piece_box.position.y += -shadow_margin
				else:
					sushi_layer.position.x = 0
					sushi_layer.position.y = 0
				over_layer.add_child(piece_box)
	
	color_rect.custom_minimum_size = Vector2(piece_width() * Global.CELL_SIZE - margin, piece_width() * Global.CELL_SIZE - margin)
	color_rect.color = Color.WHITE
	color_rect.color.a = 0.1
	color_rect.pivot_offset = color_rect.custom_minimum_size / 2
	
	sprite_2d.scale = Vector2.ONE * (Global.CELL_SIZE / Global.IMAGE_CELL_SIZE)
	match shape_definition:
		Global.SUSHI_SHAPES[0]:
			sprite_2d.texture = images[0]
			sushi_layer.position = Vector2(Global.CELL_SIZE / 2, Global.CELL_SIZE / 2) 
			if not is_placed:
				sushi_layer.position.x += shadow_margin 
				sushi_layer.position.y += -shadow_margin
		Global.SUSHI_SHAPES[1]:
			sprite_2d.texture = images[1]
			if len(shape) == 1:
				sushi_layer.position = Vector2(Global.CELL_SIZE, Global.CELL_SIZE / 2)
			else:
				sushi_layer.position = Vector2(Global.CELL_SIZE / 2, Global.CELL_SIZE)
			if not is_placed:
				sushi_layer.position.x += shadow_margin 
				sushi_layer.position.y += -shadow_margin
		Global.SUSHI_SHAPES[2]:
			sprite_2d.texture = images[2]
			sushi_layer.position = Vector2(Global.CELL_SIZE, Global.CELL_SIZE) 
			if not is_placed:
				sushi_layer.position.x += shadow_margin 
				sushi_layer.position.y += -shadow_margin
		Global.SUSHI_SHAPES[3]:
			sprite_2d.texture = images[3]
			sushi_layer.position = Vector2(Global.CELL_SIZE, Global.CELL_SIZE) 
			if not is_placed:
				sushi_layer.position.x += shadow_margin 
				sushi_layer.position.y += -shadow_margin
		_:
			push_error("Not implemented shape for sushi piece")
	

func play_wrong_place_animation():
	animation_player.play("wrong_placement")
	

func piece_width():
	var width = 0
	for row in piece_height():
		if len(shape[row]) > width:
			width = len(shape[row])
	return width

func piece_height():
	return len(shape)
