extends ColorRect


func _draw():
	var width := size.x
	var height := size.y
	
	for i in range(Global.CELL_SIZE, width, Global.CELL_SIZE):
		draw_line(Vector2(i, 0), Vector2(i, height), Color.INDIAN_RED, 1.0)
		
	for i in range(Global.CELL_SIZE, height, Global.CELL_SIZE):
		draw_line(Vector2(0, i), Vector2(width, i), Color.INDIAN_RED, 1.0)
