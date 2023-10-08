@tool
extends Node2D

@export var rows := 3:
	set(new_rows):
		rows = new_rows
		create_occupation_matrix()
		draw_grid()
		
@export var cols := 3:
	set(new_cols):
		cols = new_cols
		create_occupation_matrix()
		draw_grid()
		
@export var piece_size := 128:
	set(new_value):
		piece_size = new_value
		create_occupation_matrix()
		draw_grid()
		
@export var piece: Piece

@onready var movement_timer = $MovementTimer
@onready var background_grid = $BackgroundGrid
@onready var placed_pieces_container = $PlacedPiecesContainer

var scene = preload("res://grid/square.tscn")

var pieces_placed: Array[Piece] = []
var grid_matrix: Array = []
var cur_scene_index = 0

var shapes = [
	load("res://piece/one.tres"),
	load("res://piece/bar2.tres"),
	load("res://piece/l_mini.tres"),
	load("res://piece/square.tres"),
]

func _ready():	
	create_occupation_matrix()
	draw_grid()
	

func _process(delta):
	if Engine.is_editor_hint():
		return 
		
	if Input.is_action_just_pressed("ui_rotate"):
		piece.rotate_piece()
		
	if Input.is_action_just_pressed("ui_place_piece"):
		var can_place := can_place()
		if can_place:
			for v in piece.children_position(get_piece_position_in_grid()):
				grid_matrix[v.y][v.x] = true
			piece.select()
			pieces_placed.append(piece)
			piece.reparent(placed_pieces_container)
			piece = piece.duplicate() as Piece
			add_child(piece)
			piece.deselect()
			draw_grid()
		else:
			print("Cannot place piece here")
			
	if Input.is_action_just_pressed("ui_change_piece"):
		cur_scene_index = (cur_scene_index + 1) % len(shapes)
		var shape = shapes[cur_scene_index]
		piece.positions = shape
		piece.draw()
		
	if movement_timer.is_stopped():
		var movement_vector := get_movement_vector()
		
		var new_position = piece.position + movement_vector * piece_size
		var can_move = true
		for v in piece.children_position(get_position_in_grid(new_position)):
			if is_outside(v):
				can_move = false
		if can_move:
			piece.position = new_position
		
		movement_timer.start()
	
	
func draw_grid():
	if background_grid == null:
		return
		
	for child in background_grid.get_children():
		if not child is ColorRect:
			background_grid.remove_child(child)
			
	for row in rows:
		for col in cols:
			var square = scene.instantiate()
			background_grid.add_child(square)
			square.scale = Vector2.ONE * piece_size / 128
			square.position.x += col * piece_size 
			square.position.y += row * piece_size 

	for piece in pieces_placed:
		piece.draw()


func create_occupation_matrix():
	grid_matrix = []
	for i in range(rows):
		var row = []
		for j in range(cols):
			row.append(false)
		grid_matrix.append(row)


func can_place() -> bool:
	for v in piece.children_position(get_piece_position_in_grid()):
		if is_outside(v):
			return false
		if grid_matrix[v.y][v.x]:
			return false
	return true
	

func is_outside(v: Vector2i) -> bool:
	return v.x < 0 or v.x >= cols or v.y < 0 or v.y >= rows


func get_piece_position_in_grid() -> Vector2i:
	return get_position_in_grid(piece.position)
	
	
func get_position_in_grid(position: Vector2):
	return Vector2i((position / piece_size).round())


func get_movement_vector() -> Vector2:
	var x_movement = Input.get_action_raw_strength("ui_right") - Input.get_action_raw_strength("ui_left")
	var y_movement = Input.get_action_raw_strength("ui_down") - Input.get_action_raw_strength("ui_up")
	return Vector2(x_movement, y_movement)
