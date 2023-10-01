extends ColorRect

@onready var sushi_piece: SushiPiece = $SushiPiece

var rows = 0
var cols = 0
var left_margin = 0
var top_margin = 0

var sushis_placed: Array[SushiPiece] = []
var cells: Array[CellData] = []

var debug := true

func _ready():
	var width := size.x
	var height := size.y
	
	cols = floor(width / Global.CELL_SIZE)
	rows = floor(height / Global.CELL_SIZE)
	for row in rows:
		for col in cols:
			cells.append(CellData.new(Vector2i(row, col), false))
	
	if debug:
		print_board()
	
	left_margin = (size.x - cols * Global.CELL_SIZE) / 2
	top_margin = (size.y - rows * Global.CELL_SIZE) / 2
	
	select_shushi_piece(sushi_piece)


func _draw():
	var real_width = cols *  Global.CELL_SIZE
	var real_height = rows *  Global.CELL_SIZE
	
	for i in range(left_margin, cols *  Global.CELL_SIZE + left_margin + 1, Global.CELL_SIZE):
		draw_line(Vector2(i, top_margin), Vector2(i, real_height + top_margin), Color.INDIAN_RED, 1.0)
		
	for i in range(top_margin, rows *  Global.CELL_SIZE + top_margin + 1, Global.CELL_SIZE):
		draw_line(Vector2(left_margin, i), Vector2(real_width + left_margin, i), Color.INDIAN_RED, 1.0)


func on_piece_placed():
	var can_place_sushi = true
	
	var initial_position = get_cell_position(sushi_piece.position)
	for cell_index in range(len(sushi_piece.shape)):
		var final_position = initial_position + sushi_piece.shape[cell_index]
		if cells[position_to_coordinates(final_position)].is_occupied:
			can_place_sushi = false
			break
	
	if not can_place_sushi:
		sushi_piece.play_wrong_place_animation()
		return
	
	sushi_piece.place_piece()
	sushis_placed.append(sushi_piece)
	for cell_index in range(len(sushi_piece.shape)):
		var final_position = initial_position + sushi_piece.shape[cell_index]
		cells[position_to_coordinates(final_position)].is_occupied = true
		
	if debug:
		print_board()
	
	var new_sushi_piece = sushi_piece.duplicate()
	add_child(new_sushi_piece)
	select_shushi_piece(new_sushi_piece)
	

func select_shushi_piece(piece: SushiPiece):
	sushi_piece = piece
	piece.rows = rows
	piece.cols = cols
	
	piece.left_margin = left_margin
	piece.top_margin = top_margin
	piece.position.x = left_margin
	piece.position.y = top_margin
	
	piece.piece_placed.connect(on_piece_placed)
	
	
func print_board():
	print("Board status")
	for row in rows:
			var row_str = ""
			for col in cols:
				if cells[row * cols + col].is_occupied:
					row_str += "x"
				else:
					row_str += "o"
			print(row_str)
	print()
	

func position_to_coordinates(position: Vector2i) -> int:
	return position.x * cols + position.y

	
func get_cell_position(position: Vector2) -> Vector2i:
	var col = int(floor(position.x / Global.CELL_SIZE))
	var row = int(floor(position.y / Global.CELL_SIZE))
	return Vector2i(row, col)
	
