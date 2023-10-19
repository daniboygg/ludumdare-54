@tool
class_name Grid
extends Node2D

signal delivered_tray(is_complete: bool)

@export var rows := 3:
	set(new_rows):
		rows = new_rows
		if piece != null:
			piece.position = Vector2.ZERO
		create_occupation_matrix()
		draw_grid()
		
@export var cols := 3:
	set(new_cols):
		cols = new_cols
		if piece != null:
			piece.position = Vector2.ZERO
		create_occupation_matrix()
		draw_grid()
		
@export var piece_size := 128:
	set(new_value):
		piece_size = new_value
		if piece != null:
			piece.position = Vector2.ZERO
		create_occupation_matrix()
		draw_grid()
		piece.piece_size = new_value
		draw_piece()
		
@export var piece: Piece

@onready var movement_timer = $MovementTimer
@onready var background_grid = $BackgroundGrid
@onready var placed_pieces_container = $PlacedPiecesContainer
@onready var random_stream_player: AudioStreamPlayer = $RandomStreamPlayerComponent
@onready var rotation_stream_player = $RotationStreamPlayer
@onready var place_stream_player = $PlaceStreamPlayer
@onready var error_stream_player = $ErrorStreamPlayer
@onready var deliver_stream_player = $DeliverStreamPlayer

var scene = preload("res://grid/square.tscn")

var pieces_placed: Array[Piece] = []
var occupation_matrix: Array = []


func _ready():
	if not Engine.is_editor_hint():
		Global.deliver_tray_animation_end.connect(on_deliver_tray_animation_end)
	set_grid()
	draw_piece()
	

func _process(delta):
	if Engine.is_editor_hint():
		return 
		
	if Input.is_action_just_pressed("ui_deliver_tray"):
		deliver_stream_player.play_random()
		deliver_tray()
		
	if Input.is_action_just_pressed("ui_rotate"):
		rotation_stream_player.play_random()
		piece.rotate_piece()
		
	if Input.is_action_just_pressed("ui_place_piece"):
		var can_place := can_place()
		if can_place:
			place_stream_player.play_random()
			for v in piece.children_position(get_piece_position_in_grid()):
				occupation_matrix[v.y][v.x] = true
			piece.select()
			pieces_placed.append(piece)
			piece.reparent(placed_pieces_container)
			Global.sushi_placed.emit(piece)
			piece = piece.duplicate() as Piece
			add_child(piece)
			piece.deselect()
			draw_grid()
			if is_grid_full():
				deliver_tray()
		else:
			error_stream_player.play_random()
			piece.show_wrong_place()
			
	if Input.is_action_just_pressed("ui_change_piece_left"):
		var new_index := (Global.current_shape - 1) % len(Global.shapes)
		if new_index < 0:
			new_index = len(Global.shapes) - 1
		Global.set_current_shape(new_index)
		draw_piece()
		
	if Input.is_action_just_pressed("ui_change_piece_right"):
		Global.set_current_shape((Global.current_shape + 1) % len(Global.shapes))
		draw_piece()
		
	if movement_timer.is_stopped():
		var movement_vector := get_movement_vector()
		
		var new_position = piece.position + movement_vector * piece_size
		var can_move = true
		for v in piece.children_position(get_position_in_grid(new_position)):
			if is_outside(v):
				can_move = false
		if can_move:
			if new_position != piece.position:
				random_stream_player.play_random()
			piece.position = new_position
		
		movement_timer.start()


func draw_piece():
	var shape = Global.shapes[Global.current_shape]
	piece.positions = shape
	piece.draw()


func on_deliver_tray_animation_end():
	set_grid()
	

func deliver_tray():
	calculate_grid_money()
	if not Engine.is_editor_hint():
		piece.hide()
	
	if is_grid_full() && Global.pending_sushi_pieces.is_empty():
		Global.next_multiplier_level()
	else:
		Global.reset_multiplier()
		
	delivered_tray.emit(Global.pending_sushi_pieces.is_empty())


func set_grid():
	for child in placed_pieces_container.get_children():
		placed_pieces_container.remove_child(child)
	pieces_placed = []
	create_occupation_matrix()
	if not Engine.is_editor_hint():
		piece.show()
	draw_grid()


func create_occupation_matrix():
	occupation_matrix = []
	for i in range(rows):
		var row = []
		for j in range(cols):
			row.append(false)
		occupation_matrix.append(row)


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


func can_place() -> bool:
	for v in piece.children_position(get_piece_position_in_grid()):
		if is_outside(v):
			return false
		if occupation_matrix[v.y][v.x]:
			return false
	return true
	

func calculate_grid_money():
	var square_value = Global.square_value
	var multiplier = Global.current_multiplier
	
	var more_money := 0.0
	for row in rows:
		for col in cols:
			if occupation_matrix[row][col]:
				more_money += square_value * multiplier
	
	Global.add_money(more_money)
	Global.add_tray()
	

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


func is_grid_full() -> bool:
	for row in rows:
		var t = occupation_matrix[row].all(is_true)
		if not t:
			return false
	return true


func is_true(x): 
	return x
