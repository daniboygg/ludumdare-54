class_name Tip
extends Control

signal tip_closed

@export var title: String
@export var message: String

@onready var title_label = %TitleLabel
@onready var message_label = %MessageLabel
@onready var continue_button = %ContinueButton
@onready var color_rect_2 = $CanvasLayer/CenterContainer/PanelContainer/Control/ColorRect2
@onready var margin_container = $CanvasLayer/CenterContainer/PanelContainer/MarginContainer

func _ready():
	continue_button.pressed.connect(on_continue_pressed)
	title_label.text = title
	message_label.text = message
	
	get_tree().paused = true
	
	
func _process(delta):
	color_rect_2.size = margin_container.size
	
	
func on_continue_pressed():
	get_tree().paused = false
	tip_closed.emit()
	queue_free()
