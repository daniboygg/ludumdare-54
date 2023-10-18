class_name EndScreen
extends Control

@onready var money = %Money
@onready var trays = %Trays
@onready var restart = %Restart


func _ready():
	money.text = "$ %.2f" % Global.money
	trays.text = "%d" % Global.trays_delivered
	
	restart.pressed.connect(on_restart_pressed)
	
	get_tree().paused = true
	
	
func on_restart_pressed():
	get_tree().paused = false
	Global.restart_game()
	get_tree().change_scene_to_file("res://main.tscn")
