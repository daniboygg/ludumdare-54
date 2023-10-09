class_name ArenaTimeManager
extends Node

signal timeout

@export var wait_time: float = 60

@onready var timer = $Timer


func _ready():
	timer.wait_time = wait_time
	timer.start()
	timer.timeout.connect(on_timer_timeout)


func get_time_elapsed():
	return timer.time_left


func add_time(seconds: float):
	timer.start(timer.time_left + seconds)
	

func on_timer_timeout():
	timeout.emit()
