class_name NewIngredientManager
extends Node

@export var timeout_seconds: float = 5

@onready var timer = $Timer

var rows: int = 4
var cols: int = 9

var grid: Array = []
var final_shapes: Array[PieceShape] = []

var debug = false

func _ready():
	timer.wait_time = timeout_seconds
	timer.timeout.connect(on_timeout)
	
	
func generate_play():
	Global.pending_sushi_pieces = []
	grid = []
	
	for row in rows:
		var row_grid = []
		for col in cols:
			row_grid.append(false)
		grid.append(row_grid)
		
	var initial_position = Vector2i.ZERO
	final_shapes = []
	
	var stuck_limit = 50
	var stuck = 0
	while not is_grid_full():
		var piece_shape: PieceShape = Global.shapes[randi_range(1, 3)]
		var direction: Piece.Direction = randi_range(0, 3)
		
		if stuck > stuck_limit:
			if debug:
				print('I am stuck!')
			# aggresivelly fill all with ones 
			piece_shape = Global.shapes[0]
			direction = Piece.Direction.UP
			break
		
		var can_place = true
		for v in piece_shape.get_shape_for_direction(direction):
			if not can_place_in_position(initial_position + v):
				can_place = false
				break
		
		if can_place:
			for v in piece_shape.get_shape_for_direction(direction):
				grid[(initial_position + v).y][(initial_position + v).x] = true
			final_shapes.append(piece_shape)
			if stuck < stuck_limit:
				stuck = 0
			if debug:
				print_grid()
		else:
			if initial_position.x + piece_shape.get_width(direction) - 1 >= cols:
				if initial_position.y + piece_shape.get_height(direction) - 1 >= rows:
					initial_position = Vector2i.ZERO
					stuck += 1
				else:
					initial_position.y += 1
					initial_position.x = 0
			else:
				initial_position.x += 1
				
	if debug:
		print_grid()
	on_timeout()


func print_grid():
	print('** Grid **')
	for row in rows:
		var row_str := ''
		for col in cols:
			if grid[row][col]:
				row_str += 'x'
			else:
				row_str += 'o'
		print(row_str)
		
	var shapes = ''
	for i in final_shapes:
		shapes += '%s, ' % i.resource_name
	print('Shapes: ', shapes)
	print()
			
			
func is_grid_full() -> bool:
	for row in rows:
		var t = grid[row].all(is_true)
		if not t:
			return false
	return true


func is_true(x): 
	return x


func can_place_in_position(pos: Vector2i) -> bool:  
	if pos.y >= rows or pos.x >= cols:
		return false
	return not grid[pos.y][pos.x]

	
func on_timeout():
	var shape: PieceShape = final_shapes.pop_front()
	if shape == null:
		return
	Global.pending_sushi_pieces.append(shape)
	Global.new_piece.emit()
	timer.start()
	
