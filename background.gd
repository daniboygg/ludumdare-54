extends ColorRect

var rows = 0
var cols = 0
var left_margin = 0
var top_margin = 0


func _ready():
	var width := size.x
	var height := size.y
	
	cols = floor(width / Global.CELL_SIZE)
	rows = floor(height / Global.CELL_SIZE)
	
	left_margin = (size.x - cols * Global.CELL_SIZE) / 2
	top_margin = (size.y - rows * Global.CELL_SIZE) / 2
	
	for child in get_children():
		(child as SushiPiece).rows = rows
		(child as SushiPiece).cols = cols
		
		(child as SushiPiece).left_margin = left_margin
		(child as SushiPiece).top_margin = top_margin
		(child as SushiPiece).position.x = left_margin
		(child as SushiPiece).position.y = top_margin


func _draw():
	var real_width = cols *  Global.CELL_SIZE
	var real_height = rows *  Global.CELL_SIZE
	
	for i in range(left_margin, cols *  Global.CELL_SIZE + left_margin + 1, Global.CELL_SIZE):
		draw_line(Vector2(i, top_margin), Vector2(i, real_height + top_margin), Color.INDIAN_RED, 1.0)
		
	for i in range(top_margin, rows *  Global.CELL_SIZE + top_margin + 1, Global.CELL_SIZE):
		draw_line(Vector2(left_margin, i), Vector2(real_width + left_margin, i), Color.INDIAN_RED, 1.0)
