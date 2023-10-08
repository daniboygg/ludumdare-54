class_name PieceShape
extends Resource

# this possitions are vectors defining a shape in four orientations the definition of each one 
# is made with the origin 0, 0 in the top left corner
@export var shape_positions: Dictionary
@export var texture: Texture2D


func get_width(direction: Piece.Direction) -> int: 
	var positions = get_shape_for_direction(direction)
	var width = 0
	for i in positions:
		if i.x > width:
			width = i.x
	return width + 1

	
func get_height(direction: Piece.Direction) -> int:
	var positions = get_shape_for_direction(direction)
	var height = 0
	for i in positions:
		if i.y > height:
			height = i.y
	return height + 1


func get_shape_for_direction(direction: Piece.Direction) -> Array[Vector2i]:
	var array: Array[Vector2i]
	array.assign(shape_positions[direction])
	return array
