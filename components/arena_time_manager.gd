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
    # 0.1 hack because <= 0 values start the timer as is and not set the new time
	var new_time = max(timer.time_left + seconds, 0.1)
	timer.start(new_time)
	

func on_timer_timeout():
	timeout.emit()
