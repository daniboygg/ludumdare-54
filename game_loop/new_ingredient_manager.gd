extends Node

@export var timeout_seconds: float = 5

@onready var timer = $Timer


func _ready():
	timer.wait_time = timeout_seconds
	timer.timeout.connect(on_timeout)
	timer.start()
	
	
func on_timeout():
	pass
#	var new_index = randi_range(0, len(Global.SUSHI_SHAPES) - 1)
#	Global.pending_sushi_pieces.append(Global.SUSHI_SHAPES[new_index])
#
#	Global.new_ingredient.emit(new_index)
#	timer.start()
