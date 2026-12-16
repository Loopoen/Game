extends CanvasLayer

var rect: ColorRect
var busy := false
var returning_from_kitchen := false


func _ready() -> void:
	layer = 100
	rect = ColorRect.new()
	rect.color = Color.BLACK
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.modulate.a = 0.0
	add_child(rect)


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
