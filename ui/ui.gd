extends CanvasLayer

@export var arena_time_manager: Node
@onready var time_label = %TimeLabel
@onready var panel_container = %Panel
@onready var animation_player = $AnimationPlayer


func _ready():
	Global.new_ingredient.connect(on_new_ingredient)
	for child in panel_container.get_children():
		panel_container.remove_child(child)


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


func on_new_ingredient():
	var rect = ColorRect.new()
	rect.custom_minimum_size.x = 200
	rect.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	rect.position.x = get_viewport().size.x
	var destination = Vector2(panel_container.get_child_count() * (200 + 20), rect.position.y)
	
	panel_container.add_child(rect)
	
	var tween = create_tween()
	tween.tween_property(rect, "position", destination, 0.3)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	
