extends CanvasLayer

@export var arena_time_manager: Node
@onready var time_label = %TimeLabel
@onready var add_time: Label = %AddTime
@onready var money_label: Label = %MoneyLabel

@onready var panel_container = %NotificationPanel
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var table = %Table

@onready var selected_piece = %SelectedPiece

@onready var multiplier_label = %MultiplierLabel
@onready var multiplier = %Multiplier

@onready var left_pieces = %LeftPieces


var notificaton_scene = preload("res://ui/notification.tscn")
var current_money := 0


func _ready():
	Global.new_piece.connect(on_new_piece)
	Global.sushi_placed.connect(on_sushi_placed)
	Global.added_time.connect(on_added_time)
	Global.added_money.connect(on_added_money)
	Global.current_shape_changed.connect(on_current_shape_changed)
	Global.multiplier_changed.connect(on_multiplier_changed)
	set_money_label(Global.money)
	on_current_shape_changed(Global.current_shape)
	on_multiplier_changed(Global.current_multiplier)
	
	for child in panel_container.get_children():
		panel_container.remove_child(child)
		
	draw_notifications(true)
	current_money = Global.money
		

func _process(_delta):
	assert(arena_time_manager != null, "You must set an arena_time_manager")
	var time_elapsed = arena_time_manager.get_time_elapsed()
	time_label.text = format_seconds_to_string(time_elapsed)
	
	if time_elapsed <= 10:
		if not animation_player.is_playing():
			animation_player.play("wiggle")
	
	
func format_seconds_to_string(seconds: float) -> String:
	var minutes = floor(seconds / 60)
	var remaining_seconds = seconds - (minutes * 60)
	return ("%02d" % minutes) + ":" + ("%02d" % floor(remaining_seconds))


func on_new_piece():
	draw_notifications(true)
	

func on_sushi_placed(piece: Piece):
	var found := Global.pending_sushi_pieces.find(piece.positions)
	if found != -1:
		Global.placed_sushi_requested.emit()
		Global.pending_sushi_pieces.remove_at(found)

	draw_notifications(false)
	
	
func draw_notifications(animate_last: bool):
	var size := 192
	
	for child in panel_container.get_children():
		panel_container.remove_child(child)
	
	for i in len(Global.pending_sushi_pieces):
		var piece = Global.pending_sushi_pieces[i]
		var piece_index = Global.shapes.find(piece)
		
		var notification := notificaton_scene.instantiate() as Notification
		notification.custom_minimum_size.x = size
		
		if animate_last && i == len(Global.pending_sushi_pieces) - 1:
			notification.position.x = get_viewport().size.x
			
			var destination = Vector2(i * size, notification.position.y)
			var tween = create_tween()
			tween.tween_property(notification, "position", destination, 0.3)\
				.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		else:
			notification.position.x = i * size
		
		panel_container.add_child(notification)
		notification.set_sushi_piece(piece_index)
	
	set_left_pieces()
		

func on_added_time(more_time: float):
	if more_time >= 0:
		add_time.text = "+ %d" % int(more_time)
		animation_player.play("add_time")
	else:
		add_time.text = "%d" % int(more_time)
		animation_player.play("remove_time")
	
	
func on_added_money(money: float):
	var tween = create_tween()
	var more_money = Global.money - current_money
	tween.tween_method(set_money_label, current_money, Global.money, 0.3)
	if more_money >= 0:
		animation_player.play("money_change_positive")
	else:
		animation_player.play("money_change_negative")
		
		
func set_money_label(money: float):
	money_label.text = "$ %.2f" % money
	

func on_current_shape_changed(shape: int):
	var children = selected_piece.get_children() as Array[PieceLabel]
	for i in len(children):
		if i == shape:
			children[i].select()
		else:
			children[i].deselect()
	
	
func on_multiplier_changed(multiplier_amount: float):
	if multiplier_amount == 1.0:
		multiplier_label.hide()
		multiplier.hide()
	else:
		multiplier_label.show()
		multiplier.show()
		multiplier.text = "x %.2f" % multiplier_amount
		
		
func set_left_pieces():
	left_pieces.text = "%d pieces left\nfor this order" % len(Global.final_shapes)
