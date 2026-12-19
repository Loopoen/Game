extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")

const RIVER_MONOLOGUE := [
	{"name": "Thu", "text": "Mưa lạnh quá... hai bàn chân trần rớm máu hết rồi..."},
	{"name": "Thu", "text": "Ba nói nếu con dám quay về ba sẽ đánh gãy chân... Mẹ thì chỉ biết ngồi thụp khóc bên bếp củi..."},
	{"name": "Thu", "text": "Con mệt mỏi lắm rồi... không còn sức chạy nữa..."},
	{"name": "Thu", "text": "Ước gì có ai đó... đến cứu con ra khỏi tất cả sự mệt mỏi này..."},
]

@onready var girl: CharacterBody2D = $Thu
@onready var cam: Camera2D = $Camera2D

var dialog: CanvasLayer
var hint_label: Label
var ending_panel: Control
var letterbox_top: ColorRect
var letterbox_bot: ColorRect
var focus_light: PointLight2D
var tear_layer: Node2D

var ending_started := false
var ending_done := false
var crying := false
var _cry_time := 0.0
var _tears: Array[Dictionary] = []


func _ready() -> void:
	girl.control_enabled = true
	$RiverEdgeZone.body_entered.connect(_on_river_edge_entered)

	dialog = DialogBox.new()
	add_child(dialog)
	dialog.dialog_finished.connect(_on_monologue_finished)

	_build_hud()
	_build_focus_fx()


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 8
	add_child(hud)

	# Subtle cinematic letterbox bars (slide in when camera focuses on Thu crying)
	letterbox_top = ColorRect.new()
	letterbox_top.color = Color(0.01, 0.01, 0.02, 0.92)
	letterbox_top.anchor_left = 0.0
	letterbox_top.anchor_right = 1.0
	letterbox_top.offset_top = -54
	letterbox_top.offset_bottom = 0
	letterbox_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(letterbox_top)

	letterbox_bot = ColorRect.new()
	letterbox_bot.color = Color(0.01, 0.01, 0.02, 0.92)
	letterbox_bot.anchor_left = 0.0
	letterbox_bot.anchor_right = 1.0
	letterbox_bot.anchor_top = 1.0
	letterbox_bot.anchor_bottom = 1.0
	letterbox_bot.offset_top = 0
	letterbox_bot.offset_bottom = 54
	letterbox_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(letterbox_bot)

	hint_label = Label.new()
	hint_label.text = "Bước ra sát bờ sông gần cọc gỗ..."
	hint_label.position = Vector2(24, 18)
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98, 0.88))
	hint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.95))
	hint_label.add_theme_constant_override("outline_size", 4)
	hud.add_child(hint_label)

	# Ending card overlay (hidden until after monologue)
	var end_layer := CanvasLayer.new()
	end_layer.layer = 12
	add_child(end_layer)

	ending_panel = ColorRect.new()
	ending_panel.color = Color(0.01, 0.02, 0.04, 0.54)
	ending_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ending_panel.modulate.a = 0.0
	ending_panel.visible = false
	end_layer.add_child(ending_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left = -320
	vbox.offset_right = 320
	vbox.offset_top = -150
	vbox.offset_bottom = -10
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	ending_panel.add_child(vbox)

	var title := Label.new()
	title.text = "— Hết Chương 1 —"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "\"Ước gì có ai đó đến cứu con khỏi sự mệt mỏi này...\""
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.76, 0.84, 0.94))
	vbox.add_child(sub)

	var next_ch := Label.new()
	next_ch.text = "[Nhấn Space / Enter hoặc Click để sang Chương 2]"
	next_ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_ch.add_theme_font_size_override("font_size", 16)
	next_ch.add_theme_color_override("font_color", Color(1.0, 0.92, 0.56))
	vbox.add_child(next_ch)

	var replay := Label.new()
	replay.text = "[Nhấn R để chơi lại Chương 1]"
	replay.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	replay.add_theme_font_size_override("font_size", 14)
	replay.add_theme_color_override("font_color", Color(0.80, 0.80, 0.80, 0.72))
	vbox.add_child(replay)


func _build_focus_fx() -> void:
	# Soft pale moonlight focus spotlight on crouched Thu
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 0.35),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)

	focus_light = PointLight2D.new()
	focus_light.texture = tex
	focus_light.color = Color(0.68, 0.80, 1.0)
	focus_light.energy = 0.0
	focus_light.texture_scale = 1.65
	focus_light.blend_mode = Light2D.BLEND_MODE_ADD
	add_child(focus_light)

	tear_layer = _TearCanvas.new(self)
	tear_layer.z_index = 18
	add_child(tear_layer)


func _process(delta: float) -> void:
	if not crying:
		return

	_cry_time += delta

	# Gentle sobbing tremor: alternate huddled frames 2 & 3 with subtle shoulder shiver
	var sob_cycle := fmod(_cry_time, 1.5)
	girl.animated_sprite.frame = 3 if sob_cycle > 0.55 else 2
	var shiver_y := sin(_cry_time * 11.0) * 0.75 if sob_cycle > 0.65 else 0.0
	girl.animated_sprite.position.y = shiver_y

	# Subtle falling teardrop glints beneath her huddled face
	if randf() < delta * 2.2 and _tears.size() < 6:
		_tears.append({
			"x": girl.global_position.x + randf_range(4.0, 14.0),
			"y": girl.global_position.y + 18.0,
			"vy": randf_range(34.0, 52.0),
			"life": 0.0,
			"max_life": randf_range(0.55, 0.85),
		})

	for i in range(_tears.size() - 1, -1, -1):
		var t: Dictionary = _tears[i]
		t["y"] += t["vy"] * delta
		t["life"] += delta
		if t["life"] >= t["max_life"]:
			_tears.remove_at(i)

	tear_layer.queue_redraw()


func _on_river_edge_entered(body: Node) -> void:
	if body != girl or ending_started:
		return
	ending_started = true
	girl.control_enabled = false
	girl.action_locked = true
	hint_label.visible = false

	# Walk Thu gently to the exact muddy shore spot facing the dark river
	var target_pos := Vector2(534, 468)
	girl.animated_sprite.flip_h = target_pos.x < girl.global_position.x
	girl.animated_sprite.play("walk")
	var dist: float = girl.global_position.distance_to(target_pos)
	if dist > 6.0:
		var tw := create_tween()
		tw.tween_property(girl, "global_position", target_pos, clampf(dist / 95.0, 0.25, 1.2))
		await tw.finished
	if not is_inside_tree():
		return

	# Pause quietly standing in front of the dark river
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle")
	await get_tree().create_timer(0.95).timeout
	if not is_inside_tree():
		return

	# Begin smooth close-up camera zoom focusing onto bé Thu as she crouches down crying!
	focus_light.position = target_pos + Vector2(4, 18)
	var cam_tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tw.tween_property(cam, "position", Vector2(552, 496), 2.1)
	cam_tw.tween_property(cam, "zoom", Vector2(2.15, 2.15), 2.1)
	cam_tw.tween_property(focus_light, "energy", 0.95, 1.8)
	cam_tw.tween_property(letterbox_top, "offset_top", 0.0, 1.4)
	cam_tw.tween_property(letterbox_top, "offset_bottom", 46.0, 1.4)
	cam_tw.tween_property(letterbox_bot, "offset_top", -46.0, 1.4)
	cam_tw.tween_property(letterbox_bot, "offset_bottom", 0.0, 1.4)

	# Slowly crouch/sit down right beside the river edge
	girl.animated_sprite.play("defend")
	while is_inside_tree() and girl.animated_sprite.frame < 3:
		await get_tree().process_frame
	if not is_inside_tree():
		return
	girl.animated_sprite.pause()
	girl.animated_sprite.frame = 3
	crying = true

	await cam_tw.finished
	if not is_inside_tree():
		return

	dialog.start(RIVER_MONOLOGUE)


func _on_monologue_finished() -> void:
	ending_done = true
	# Gently push camera slightly closer on huddled Thu for the final poignant frame
	var close_tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	close_tw.tween_property(cam, "zoom", Vector2(2.35, 2.35), 2.5)
	close_tw.tween_property(cam, "position", Vector2(546, 492), 2.5)

	ending_panel.visible = true
	var tw := create_tween()
	tw.tween_property(ending_panel, "modulate:a", 1.0, 2.0)


func _unhandled_input(event: InputEvent) -> void:
	if not ending_done:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R:
			ending_done = false
			SceneTransition.reset_chapter_01()
			SceneTransition.change_scene("res://scenes/chapters/chapter_01/kitten.tscn", 0.8)
		elif event.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_E]:
			ending_done = false
			SceneTransition.start_chapter_02()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		ending_done = false
		SceneTransition.start_chapter_02()


class _TearCanvas extends Node2D:
	var owner_river: Node2D

	func _init(p_owner: Node2D) -> void:
		owner_river = p_owner

	func _draw() -> void:
		for t in owner_river._tears:
			var prog: float = t["life"] / t["max_life"]
			var alpha := sin(prog * PI) * 0.78
			draw_circle(Vector2(t["x"], t["y"]), 1.6, Color(0.80, 0.92, 1.0, alpha))
