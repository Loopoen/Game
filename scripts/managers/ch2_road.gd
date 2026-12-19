extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")

const REUNION_DIALOG := [
	{"name": "Mẹ Thu", "text": "Thu! Thu ơi!! Con đây rồi… Mẹ đội mưa đi tìm con nãy giờ, lo muốn đứt ruột…"},
	{"name": "Thu", "text": "Mẹ ơi… con sợ lắm… dưới sông có thứ gì đó… nó cười với con…"},
	{"name": "Mẹ Thu", "text": "Trời ơi, người con lạnh ngắt rồi kìa, chắc con hoảng quá nên nhìn nhầm thôi… Thôi theo mẹ về nhà đi con, ba mày uống mệt nên ngủ say rồi…"},
]

@onready var girl: CharacterBody2D = $Thu
@onready var mother = $MeThu

var dialog: CanvasLayer
var hint_label: Label
var guide_canvas: Node2D
var met_mom := false
var _time := 0.0
var _hover_mom := false


func _ready() -> void:
	girl.control_enabled = false
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("run")

	mother.animated_sprite.flip_h = true
	mother.animated_sprite.play("shock_cry")

	dialog = DialogBox.new()
	add_child(dialog)
	dialog.line_changed.connect(func(speaker: String) -> void:
		if speaker == "Mẹ Thu":
			mother.animated_sprite.flip_h = true
			mother.animated_sprite.play("talk")
		else:
			mother.animated_sprite.flip_h = true
			mother.animated_sprite.play("idle")
	)
	dialog.dialog_finished.connect(_on_dialog_finished)

	guide_canvas = _RoadGuideCanvas.new(self)
	guide_canvas.z_index = 14
	add_child(guide_canvas)

	_build_hud()

	# Breathless sprint entrance diagonally along the muddy main road
	var tw := create_tween()
	tw.tween_property(girl, "position", Vector2(265, 434), 0.95)
	await tw.finished
	if not is_inside_tree():
		return
	girl.animated_sprite.play("idle")
	girl.control_enabled = true
	mother.say("Thu ơi… con ở đâu rồi…", 3.2)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 8
	add_child(hud)

	hint_label = Label.new()
	hint_label.text = "Chạy lại chỗ Mẹ đang đứng tìm dưới cột đèn (hoặc Click vào Mẹ)"
	hint_label.position = Vector2(24, 18)
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.80, 0.92))
	hint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.95))
	hint_label.add_theme_constant_override("outline_size", 4)
	hud.add_child(hint_label)


func _process(delta: float) -> void:
	_time += delta
	_hover_mom = (not met_mom and get_global_mouse_position().distance_to(mother.global_position) <= 68.0)
	guide_canvas.queue_redraw()

	if not met_mom and girl.control_enabled:
		if girl.global_position.distance_to(mother.global_position) <= 105.0:
			_trigger_reunion()


func _unhandled_input(event: InputEvent) -> void:
	if met_mom or dialog.visible or not girl.control_enabled:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if get_global_mouse_position().distance_to(mother.global_position) <= 82.0:
			get_viewport().set_input_as_handled()
			_walk_to_mom_and_meet()


func _walk_to_mom_and_meet() -> void:
	if met_mom:
		return
	girl.control_enabled = false
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("run")
	# Follow the diagonal muddy road straight up to Mom under the streetlamp
	var target: Vector2 = Vector2(624, 308)
	var dist: float = girl.global_position.distance_to(target)
	var tw := create_tween()
	tw.tween_property(girl, "global_position", target, clampf(dist / 220.0, 0.25, 1.5))
	await tw.finished
	if is_inside_tree():
		_trigger_reunion()


func _trigger_reunion() -> void:
	if met_mom:
		return
	met_mom = true
	girl.control_enabled = false
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle")
	hint_label.visible = false
	dialog.start(REUNION_DIALOG)


func _on_dialog_finished() -> void:
	# Walk home together strictly following the curved dirt road on the background toward the distant glowing house!
	var thu_col := girl.get_node_or_null("CollisionShape2D")
	if thu_col:
		thu_col.set_deferred("disabled", true)
	var mom_col := mother.get_node_or_null("CollisionShape2D")
	if mom_col:
		mom_col.set_deferred("disabled", true)

	# Step 1: curve gently up around the streetlamp fork onto the upper road
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("walk")
	mother.animated_sprite.flip_h = true
	mother.animated_sprite.play("walk")

	var tw1 := create_tween().set_parallel(true)
	tw1.tween_property(mother, "global_position", Vector2(676, 244), 0.70)
	tw1.tween_property(girl, "global_position", Vector2(648, 266), 0.70)
	await tw1.finished
	if not is_inside_tree():
		return

	# Step 2: turn up-left along the upper dirt lane heading straight toward the lit house in the rain
	girl.animated_sprite.flip_h = true
	girl.animated_sprite.play("walk")
	mother.animated_sprite.flip_h = true
	mother.animated_sprite.play("walk")

	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(mother, "global_position", Vector2(396, 162), 1.65)
	tw2.tween_property(girl, "global_position", Vector2(438, 178), 1.65)
	tw2.tween_property(mother, "scale", Vector2(0.72, 0.72), 1.65)
	tw2.tween_property(girl, "scale", Vector2(0.58, 0.58), 1.65)
	tw2.tween_property(mother, "modulate:a", 0.0, 0.95).set_delay(0.75)
	tw2.tween_property(girl, "modulate:a", 0.0, 0.95).set_delay(0.75)
	await tw2.finished
	if is_inside_tree():
		SceneTransition.change_scene("res://scenes/chapters/chapter_02/ch2_home_night.tscn", 0.85)


class _RoadGuideCanvas extends Node2D:
	var o: Node2D

	func _init(p_owner: Node2D) -> void:
		o = p_owner

	func _draw() -> void:
		if o.met_mom:
			return
		var pulse := 0.5 + 0.5 * sin(o._time * 4.2)
		var p: Vector2 = o.mother.global_position + Vector2(0, 56)
		var col := Color(1.0, 0.94, 0.58, 0.92) if o._hover_mom else Color(1.0, 0.88, 0.45, 0.45 + pulse * 0.35)
		draw_set_transform(p, 0.0, Vector2(1.0, 0.45))
		draw_arc(Vector2.ZERO, 26.0 + pulse * 8.0, 0.0, TAU, 26, col, 2.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
