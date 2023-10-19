class_name EndScreen
extends Control

@onready var money = %Money
@onready var trays = %Trays
@onready var restart = %Restart

var start_money = 0

func _ready():
	money.text = "$ %.2f" % start_money
	trays.text = "%d" % Global.trays_delivered
	
	restart.pressed.connect(on_restart_pressed)
	
	get_tree().paused = true
	
	var tween = create_tween()
	tween.tween_method(set_money_label, start_money, Global.money, 1)
	
	
func set_money_label(current_money: float):
	money.text = "$ %.2f" % current_money
	
	
func on_restart_pressed():
	get_tree().paused = false
	Global.restart_game()
	get_tree().change_scene_to_file("res://main.tscn")
