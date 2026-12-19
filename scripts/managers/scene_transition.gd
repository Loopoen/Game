extends CanvasLayer

var rect: ColorRect
var busy := false
var returning_from_kitchen := false
# Chapter 01 story progression:
# "kitchen_spices" -> peaceful cooking with Mom (get spices)
# "house_sweep"    -> peaceful sweeping living room -> Dad bangs on front door!
# "chase"          -> dark gloomy chase (living room -> kitchen -> trail -> river)
var story_phase := "kitchen_spices"


func _ready() -> void:
	layer = 100
	rect = ColorRect.new()
	rect.color = Color.BLACK
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.modulate.a = 0.0
	add_child(rect)


func reset_chapter_01() -> void:
	story_phase = "kitchen_spices"
	returning_from_kitchen = false


func start_chapter_02() -> void:
	story_phase = "chapter_02"
	returning_from_kitchen = false
	change_scene("res://scenes/chapters/chapter_02/ch2_river.tscn", 0.85)


func change_scene(path: String, duration := 0.5) -> void:
	if busy:
		return
	busy = true
	await _fade(1.0, duration)
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade(0.0, duration)
	busy = false


func _fade(to: float, duration: float) -> void:
	var tw := create_tween()
	tw.tween_property(rect, "modulate:a", to, duration)
	await tw.finished
