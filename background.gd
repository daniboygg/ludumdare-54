extends ColorRect

var rows = 0
var cols = 0
var left_margin = 0
var top_margin = 0

var sushi_scene = preload("res://sushi/sushi_piece.tscn")

var sushi_piece: SushiPiece = null

var cells = []  # array of arrays true if cell occupied

var debug := false

func _ready():
	var width := size.x
	var height := size.y
	
	color = Color.SANDY_BROWN.darkened(0.55)
	Global.sushis_placed = []
	
	cols = floor(width / Global.CELL_SIZE)
	rows = floor(height / Global.CELL_SIZE)
	for row in rows:
		var row_cells = []
		for col in cols:
			row_cells.append(false)
		cells.append(row_cells)
	
	if debug:
		print_board()
	
	left_margin = (size.x - cols * Global.CELL_SIZE) / 2
	top_margin = (size.y - rows * Global.CELL_SIZE) / 2
	
	generate_next_piece()


func _draw():
	var real_width = cols *  Global.CELL_SIZE
	var real_height = rows *  Global.CELL_SIZE
	var grid_color = Color.SANDY_BROWN.darkened(0.7)
	
	var small_width = 1
	var big_width = 20
	
	var right_border = cols *  Global.CELL_SIZE + left_margin
	for i in range(left_margin, right_border + 1, Global.CELL_SIZE):
		if i == left_margin:
			draw_line(Vector2(i - big_width / 2, top_margin), Vector2(i - big_width / 2, real_height + top_margin), grid_color, big_width)
		elif i == right_border:
			draw_line(Vector2(i + big_width / 2, top_margin), Vector2(i + big_width / 2, real_height + top_margin), grid_color, big_width)
		else:
			draw_line(Vector2(i, top_margin), Vector2(i, real_height + top_margin), grid_color, small_width)
		
	var bottom_border =  rows *  Global.CELL_SIZE + top_margin
	for i in range(top_margin, bottom_border + 1, Global.CELL_SIZE):
		if i == round(top_margin):
			draw_line(Vector2(left_margin - big_width, i - big_width / 2), Vector2(real_width + left_margin + big_width, i - big_width / 2), grid_color, big_width)
		elif i ==  round(bottom_border):
			draw_line(Vector2(left_margin - big_width, i + big_width / 2), Vector2(real_width + left_margin + big_width, i + big_width / 2), grid_color, big_width)
		else:
			draw_line(Vector2(left_margin, i), Vector2(real_width + left_margin, i), grid_color, small_width)


func on_piece_placed():
	for row in len(sushi_piece.shape):
		for col in len(sushi_piece.shape[row]):
			var checking_position = get_cell_position(Vector2(
				sushi_piece.position.x + col * Global.CELL_SIZE + 1,
				sushi_piece.position.y + row * Global.CELL_SIZE + 1,
			))
			if sushi_piece.shape[row][col]:
				if checking_position.x < 0 or checking_position.x >= rows:
					sushi_piece.play_wrong_place_animation()
					return
					
				if checking_position.y < 0 or checking_position.y >= cols:
					sushi_piece.play_wrong_place_animation()
					return
				
				if cells[checking_position.x][checking_position.y]:
					sushi_piece.play_wrong_place_animation()
					return
		
	
	sushi_piece.place_piece()
	Global.sushis_placed.append(sushi_piece)
	var found = Global.pending_sushi_pieces.find(sushi_piece.shape_definition)
	if found != -1:
		Global.placed_sushi_requested.emit()
	Global.sushi_placed.emit(sushi_piece)	
	
	for row in len(sushi_piece.shape):
		for col in len(sushi_piece.shape[row]):
			var checking_position = get_cell_position(Vector2(
				sushi_piece.position.x + col * Global.CELL_SIZE + 1,
				sushi_piece.position.y + row * Global.CELL_SIZE + 1,
			))
			if sushi_piece.shape[row][col]:
				cells[checking_position.x][checking_position.y] = true
		
	if debug:
		print_board()
	
	generate_next_piece()


func generate_next_piece():
	var new_sushi_piece := sushi_scene.instantiate() as SushiPiece
	if sushi_piece != null:
		new_sushi_piece.shape_definition = sushi_piece.shape_definition
		
	sushi_piece = new_sushi_piece
	Global.sushi_piece = new_sushi_piece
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
	for row in len(cells):
		var row_str = ""
		for col in len(cells[row]):
			row_str += "x" if cells[row][col] else "o"
		print(row_str)
	print()
	

func position_to_coordinates(pos: Vector2i) -> int:
	return pos.x * cols + pos.y

	
func get_cell_position(position: Vector2) -> Vector2i:
	var col = int(floor(position.x / Global.CELL_SIZE))
	var row = int(floor(position.y / Global.CELL_SIZE))
	return Vector2i(row, col)
	
