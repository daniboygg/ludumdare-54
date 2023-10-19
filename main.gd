extends Node

@onready var new_ingredient_manager: NewIngredientManager = $NewIngredientManager as NewIngredientManager
@onready var arena_time_manager: ArenaTimeManager = $ArenaTimeManager
@onready var grid_container: Node2D = $GridContainer
@onready var grid: Grid = $GridContainer/Grid
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var grid_scene = preload("res://grid/grid.tscn")
var end_scene = preload("res://ui/end.tscn")
var tip_scene = preload("res://ui/tip.tscn")

enum Level {ONE, TWO, THREE, FOUR}
var current_level := Level.ONE

func _ready():
	arena_time_manager.timeout.connect(on_timeout)
	Global.placed_sushi_requested.connect(on_placed_sushi_requested)
	animation_player.animation_finished.connect(on_animation_finished)
	grid.delivered_tray.connect(on_delivered_tray)

	set_level(current_level)
	
	if Global.show_first_how_to_play:
		Global.show_first_how_to_play = false
		var tip = tip_scene.instantiate() as Tip
		tip.title = "Your new job!!"
		tip.message = "You are in charge of prepare sushi trays in time, "\
			+ "make as much money as possible!!\n\n"\
			+ "Try to complete all the pieces in the order (top of the screen)\n\n"\
			+ "Sometimes the order will not fill the full tray, but you'll get a reward if the tray is full"
		add_child(tip)
		
		await tip.tip_closed
		
		remove_child(tip)
		
		Global.show_first_how_to_play = false
		tip = tip_scene.instantiate() as Tip
		tip.title = "How to play"
		tip.message = "Move the pieces around with WASD or arrow keys\n\n" \
			 + "Select the pieces with Q/E\n\n"\
			 + "Rotate with R\n\n"\
			 + "Place sushi piece in tray with SPACE\n\n"\
			 + "Deliver sushi tray with G" 
		add_child(tip)
		
		await tip.tip_closed


func _process(delta):
	pass
#	if Input.is_action_just_pressed("ui_create_ingredient"):
#		set_level((current_level + 1) % 3)
	
	
func on_timeout():
	var end = end_scene.instantiate() as EndScreen
	add_child(end)


func on_delivered_tray(is_complete: bool):
	animation_player.play("deliver_tray")
	if not is_complete:
		if Global.show_first_deliver_incomplete:
			Global.show_first_deliver_incomplete = false
			var tip = tip_scene.instantiate() as Tip
			tip.title = "Careful!!"
			tip.message = "If you deliver the tray before complete the order " \
				 + "your time will be reduced!\n\n"\
				 + "This time is fine, make sure it does not happen again!"
			add_child(tip)
		else:
			arena_time_manager.add_time(Global.decrease_time)
			Global.added_time.emit(Global.decrease_time)
	

func on_animation_finished(name):
	if name == "deliver_tray":
		Global.deliver_tray_animation_end.emit()
		
		match Global.trays_delivered:
			1:
				set_level(Level.TWO)
			2:
				set_level(Level.THREE)
			var limit:
				if limit > 3 && current_level != Level.FOUR: 
					set_level(Level.FOUR)
				else:
					new_ingredient_manager.generate_play()
		
		animation_player.play("new_tray")
		
	if name == "new_tray":
		pass
		
		
func set_level(level: Level):
	current_level = level
	var rows := 4
	var cols := 9
	var size := 128
	match level:
		Level.ONE:
			rows = 3
			cols = 7
			size = 164
		Level.TWO:
			rows = 4
			cols = 9
			size = 128
			Global.decrease_time = -7
			Global.increase_time = 3
		Level.THREE:
			rows = 4
			cols = 10
			size = 114
			Global.decrease_time = -9
			Global.increase_time = 2
		Level.FOUR:
			rows = 5
			cols = 11
			size = 100
			Global.decrease_time = -10
			Global.increase_time = 1
	
	grid.rows = rows
	grid.cols = cols
	grid.piece_size = size
	new_ingredient_manager.rows = grid.rows
	new_ingredient_manager.cols = grid.cols
	
	new_ingredient_manager.generate_play()


func on_placed_sushi_requested():
	arena_time_manager.add_time(Global.increase_time)
	Global.added_time.emit(Global.increase_time)
	
