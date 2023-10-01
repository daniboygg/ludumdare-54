class_name CellData
extends Node

var position: Vector2i
var is_occupied: bool

func _init(position: Vector2i, is_occupied: bool):
	self.position = position
	self.is_occupied = is_occupied
