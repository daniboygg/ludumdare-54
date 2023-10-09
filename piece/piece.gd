class_name Piece
extends Node2D

enum Direction {UP, RIGHT, DOWN, LEFT }
const SPRITE_GRID_SIZE := 64

@export var direction: Direction = Direction.UP
@export var positions: PieceShape
@export var piece_size: int = 128

@onready var graphics = $Graphics
@onready var background_squares = $Graphics/BackgroundSquares
@onready var sprite_2d: Sprite2D = $Graphics/Sprite2D
@onready var animation_player = $AnimationPlayer

var is_selected := false

var tween: Tween

func _ready():
	draw()
		

func rotate_piece():
	if tween && tween.is_running():
		return
		
	match direction:
		Direction.UP:
			direction = Direction.RIGHT
		Direction.RIGHT:
			direction = Direction.DOWN
		Direction.DOWN:
			direction = Direction.LEFT
		Direction.LEFT:
			direction = Direction.UP
	draw()
	

func select():
	is_selected = true
	draw()
	

func deselect():
	is_selected = false
	draw()
	

func show_wrong_place():
	if tween:
		tween.kill()
	tween = create_tween()
	var original_rotation = rotation_per_direction()
	var anim_rotation = PI / 15
	var time = 0.05
	tween.tween_property(sprite_2d, 'rotation', original_rotation + anim_rotation, time).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(sprite_2d, 'rotation', original_rotation, time).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(sprite_2d, 'rotation', original_rotation - anim_rotation, time).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(sprite_2d, 'rotation', original_rotation, time).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(sprite_2d, 'rotation', original_rotation + anim_rotation, time).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(sprite_2d, 'rotation', original_rotation, time).set_trans(Tween.TRANS_CUBIC)

	
func children_position(initial_pos: Vector2i = Vector2i.ZERO) -> Array[Vector2i]:
	var new_positions: Array[Vector2i] = []
	for v in positions.get_shape_for_direction(direction):
		new_positions.append(initial_pos + v)
	return new_positions


func draw():
	if positions == null:
		return 
		
	sprite_2d.texture = positions.texture
	var piece_height = positions.get_height(direction)
	var piece_width = positions.get_width(direction)
	sprite_2d.scale = Vector2.ONE * piece_size / SPRITE_GRID_SIZE
	sprite_2d.position = Vector2(piece_size * piece_width / 2, piece_size * piece_height / 2) 
	sprite_2d.rotation = rotation_per_direction()
		
	for child in background_squares.get_children():
		background_squares.remove_child(child)
	for i in positions.get_shape_for_direction(direction):
		var rect := ColorRect.new()
		if is_selected:
			rect.color = Color('432f09', 0.6)
		else:
			rect.color = Color('b6b0954f', 0.6)
		background_squares.add_child(rect)
		rect.custom_minimum_size = Vector2.ONE * piece_size
		rect.position = i * piece_size
		
	if is_selected:
		graphics.position = Vector2.ZERO
	else:
		graphics.position = Vector2(1, -1) * 10

func rotation_per_direction():
	match direction:
		Direction.UP:
			return 0
		Direction.RIGHT:
			return PI / 2
		Direction.DOWN:
			return PI 
		Direction.LEFT:
			return 3 * PI / 2
	printerr('Direction not supported')
	
