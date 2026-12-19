extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")

const OPEN_DIALOG := [
	{"name": "", "text": "Thu ngồi thụp trên phiến đá lạnh bên bờ sông đen thẳm, lầm bầm một mình trong tiếng mưa rơi..."},
	{"name": "Thu", "text": "Ước gì… có ai đó… giúp mình… mình không muốn sống nữa… mệt quá…"},
	{"name": "", "text": "Giọng cô nức nở, nước mắt cứ nhòe đi tầm nhìn. Bỗng dưới lòng sông đen đặc trồi lên một thứ gì đó như hòn đá nhỏ… nhưng nó còn đen hơn cả lòng sông bây giờ."},
]

const ENTITY_REVEAL_DIALOG := [
	{"name": "", "text": "Cô nheo mắt cố nhìn cho rõ… Thứ đó bỗng vặn vẹo, từ từ nặn ra một khuôn mặt nhoẻn miệng cười méo mó — không hề giống khuôn mặt người."},
	{"name": "", "text": "Mái tóc đen xòa dài lềnh bềnh trên mặt nước, làn da từ đen thui chuyển sang trắng bệch nhợt nhạt, đôi mắt đen láy trừng trừng nhìn cô."},
	{"name": "", "text": "Thu hoảng sợ thụt lùi lại, tay vịn rịn ra mồ hôi lạnh, miệng run rẩy không thể hét lên nổi một tiếng…"},
	{"name": "???", "text": "…để tôi… giúp…", "horror": true, "name_color": Color(0.66, 0.16, 0.20), "text_color": Color(0.68, 0.58, 0.62), "speed": 0.105},
]

const AFTER_SINK_DIALOG := [
	{"name": "", "text": "Rồi nó chìm nghỉm xuống dòng sông lạnh cóng, chỉ còn những vòng nước đen loang ra."},
	{"name": "Thu", "text": "Không… mình vừa vướng vào thứ kinh khủng gì thế này?! Phải chạy ngay… chạy ra đường lớn!!"},
]

@onready var girl: CharacterBody2D = $Thu
@onready var entity_sprite: AnimatedSprite2D = $WaterEntity
@onready var cam: Camera2D = $Camera2D

var dialog: CanvasLayer
var fx_canvas: Node2D
var hint_label: Label
var whisper_label: Label
var title_overlay: ColorRect
var entity_light: PointLight2D

# Stages: "intro", "wait_inspect", "reveal", "flee", "leaving"
var stage := "intro"
var _time := 0.0
var _rock_pos := Vector2(526, 514)
var _entity_pos := Vector2(796, 424)
var _black_lump_alpha := 0.0
var _lump_morph := 0.0
var _show_lump := false
var _entity_ripples: Array[Dictionary] = []
var _hover_entity := false
var _hover_exit := false
var _sob_active := true


func _ready() -> void:
	girl.control_enabled = false
	girl.action_locked = true
	girl.position = Vector2(522, 464)
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("defend")
	girl.animated_sprite.pause()
	girl.animated_sprite.frame = 3

	$ExitToRoad.body_entered.connect(_on_exit_entered)

	dialog = DialogBox.new()
	add_child(dialog)
	dialog.dialog_finished.connect(_on_dialog_finished)

	fx_canvas = _RiverHorrorCanvas.new(self)
	fx_canvas.z_index = 14
	add_child(fx_canvas)

	_build_entity_light()
	_build_ui()
	_start_intro_sequence()


func _build_entity_light() -> void:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(0.75, 0.90, 1.0, 0.45),
		Color(0.5, 0.7, 1.0, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)

	entity_light = PointLight2D.new()
	entity_light.position = _entity_pos
	entity_light.texture = tex
	entity_light.color = Color(0.68, 0.86, 1.0)
	entity_light.energy = 0.0
	entity_light.texture_scale = 2.1
	entity_light.blend_mode = Light2D.BLEND_MODE_ADD
	add_child(entity_light)


func _build_ui() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 8
	add_child(hud)

	hint_label = Label.new()
	hint_label.position = Vector2(24, 18)
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color(0.88, 0.92, 0.98, 0.92))
	hint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.05, 0.96))
	hint_label.add_theme_constant_override("outline_size", 4)
	hint_label.visible = false
	hud.add_child(hint_label)

	whisper_label = Label.new()
	whisper_label.text = "… để tôi… giúp… "
	whisper_label.position = _entity_pos + Vector2(-150, -68)
	whisper_label.custom_minimum_size = Vector2(300, 0)
	whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var horror_base: FontFile = load("res://assets/fonts/horror_whisper.ttf")
	if horror_base:
		var hf := FontVariation.new()
		hf.base_font = horror_base
		hf.spacing_glyph = 5
		hf.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.24, 1.0), Vector2.ZERO)
		whisper_label.add_theme_font_override("font", hf)
	whisper_label.add_theme_font_size_override("font_size", 30)
	whisper_label.add_theme_color_override("font_color", Color(0.66, 0.54, 0.58, 0.96))
	whisper_label.add_theme_color_override("font_outline_color", Color(0.01, 0.0, 0.02, 0.98))
	whisper_label.add_theme_constant_override("outline_size", 8)
	whisper_label.add_theme_color_override("font_shadow_color", Color(0.32, 0.02, 0.05, 0.90))
	whisper_label.add_theme_constant_override("shadow_offset_x", 3)
	whisper_label.add_theme_constant_override("shadow_offset_y", 4)
	whisper_label.z_index = 25
	whisper_label.modulate.a = 0.0
	add_child(whisper_label)

	# Chapter 2 title banner
	var title_layer := CanvasLayer.new()
	title_layer.layer = 14
	add_child(title_layer)

	title_overlay = ColorRect.new()
	title_overlay.color = Color(0.01, 0.01, 0.02, 0.90)
	title_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_layer.add_child(title_overlay)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left = -320
	vbox.offset_right = 320
	vbox.offset_top = -65
	vbox.offset_bottom = 65
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	title_overlay.add_child(vbox)

	var t1 := Label.new()
	t1.text = "— CHƯƠNG 2 —"
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t1.add_theme_font_size_override("font_size", 34)
	t1.add_theme_color_override("font_color", Color(0.92, 0.90, 0.84))
	vbox.add_child(t1)

	var t2 := Label.new()
	t2.text = "Lời Hồi Đáp Từ Dòng Sông Đen"
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t2.add_theme_font_size_override("font_size", 18)
	t2.add_theme_color_override("font_color", Color(0.68, 0.80, 0.94))
	vbox.add_child(t2)


func _start_intro_sequence() -> void:
	await get_tree().create_timer(1.8).timeout
	if not is_inside_tree():
		return
	var tw := create_tween()
	tw.tween_property(title_overlay, "modulate:a", 0.0, 1.3)
	await tw.finished
	if not is_inside_tree():
		return
	title_overlay.visible = false
	dialog.start(OPEN_DIALOG)


func _process(delta: float) -> void:
	_time += delta

	if _sob_active:
		var sob := fmod(_time, 1.45)
		girl.animated_sprite.frame = 3 if sob > 0.55 else 2
		girl.animated_sprite.position.y = sin(_time * 10.5) * 0.7 if sob > 0.65 else 0.0

	if _show_lump and randf() < delta * 2.4 and _entity_ripples.size() < 7:
		_entity_ripples.append({
			"r": 14.0,
			"max_r": randf_range(68.0, 118.0),
			"life": 0.0,
			"max_life": randf_range(1.1, 1.7),
		})

	for i in range(_entity_ripples.size() - 1, -1, -1):
		var rp: Dictionary = _entity_ripples[i]
		rp["life"] += delta
		if rp["life"] >= rp["max_life"]:
			_entity_ripples.remove_at(i)

	if entity_sprite.visible:
		entity_sprite.position.y = _entity_pos.y + sin(_time * 2.6) * 2.5
	if whisper_label and whisper_label.modulate.a > 0.05:
		whisper_label.position.x = _entity_pos.x - 150.0 + sin(_time * 29.0) * 1.8 + cos(_time * 17.0) * 1.2

	var mouse_world := get_global_mouse_position()
	_hover_entity = (stage == "wait_inspect" and mouse_world.distance_to(_entity_pos) <= 78.0)
	_hover_exit = (stage == "flee" and mouse_world.x <= 230.0 and mouse_world.y >= 220.0 and mouse_world.y <= 470.0)

	fx_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if dialog.visible:
		return

	if stage == "wait_inspect":
		var trigger := false
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if get_global_mouse_position().distance_to(_entity_pos) <= 95.0:
				trigger = true
		elif event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
				trigger = true
		if trigger:
			get_viewport().set_input_as_handled()
			_begin_entity_reveal()
	elif stage == "flee":
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var mp := get_global_mouse_position()
			if mp.x <= 230.0 and mp.y >= 220.0 and mp.y <= 470.0:
				get_viewport().set_input_as_handled()
				_run_out_to_road()


func _on_dialog_finished() -> void:
	if stage == "intro":
		stage = "wait_inspect"
		_show_lump = true
		var tw := create_tween()
		tw.tween_property(self, "_black_lump_alpha", 1.0, 1.1)
		hint_label.text = "[Click vào khối đen trên mặt sông / Nhấn E] Nheo mắt nhìn kỹ xem thứ đó là gì"
		hint_label.visible = true
	elif stage == "reveal":
		_sink_entity_sequence()
	elif stage == "after_sink":
		stage = "flee"
		girl.action_locked = false
		girl.control_enabled = true
		hint_label.text = "Chạy trốn về phía con đường lớn bên trái! (WASD / Mũi tên + Shift hoặc Click lối trái)"
		hint_label.visible = true


func _begin_entity_reveal() -> void:
	stage = "reveal"
	_sob_active = false
	girl.animated_sprite.position.y = 0.0
	hint_label.visible = false

	# Zoom camera slightly to frame Thu and the emerging entity on the black water
	var cam_tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tw.tween_property(cam, "position", Vector2(652, 442), 1.4)
	cam_tw.tween_property(cam, "zoom", Vector2(1.48, 1.48), 1.4)

	# Morph from pitch-black lump to twisted pale smiling human-sized pixel entity
	entity_sprite.visible = true
	entity_sprite.play("haunt")
	entity_sprite.pause()
	entity_sprite.frame = 0
	entity_sprite.position = _entity_pos + Vector2(0, 14)
	entity_sprite.scale = Vector2(0.14, 0.08)
	entity_sprite.modulate = Color(0.02, 0.02, 0.04, 0.0)

	var rise_tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	rise_tw.tween_property(entity_sprite, "modulate:a", 0.96, 0.65)
	rise_tw.parallel().tween_property(entity_sprite, "scale", Vector2(0.38, 0.40), 0.95)
	rise_tw.parallel().tween_property(entity_sprite, "position:y", _entity_pos.y, 0.95)
	await rise_tw.finished
	if not is_inside_tree():
		return

	# Unsettling twitch & color shift from black to ghostly chalk-white
	for i in range(6):
		entity_sprite.scale = Vector2(0.42 + randf_range(-0.03, 0.04), 0.42 + randf_range(-0.04, 0.03))
		entity_sprite.rotation = randf_range(-0.08, 0.08)
		await get_tree().create_timer(0.08).timeout
		if not is_inside_tree():
			return

	entity_sprite.rotation = 0.0
	entity_sprite.play("haunt")
	var pale_tw := create_tween().set_parallel(true)
	pale_tw.tween_property(entity_sprite, "scale", Vector2(0.42, 0.42), 0.7)
	pale_tw.tween_property(entity_sprite, "modulate", Color(0.95, 0.98, 1.0, 0.96), 0.85)
	pale_tw.tween_property(entity_light, "energy", 1.15, 0.85)
	pale_tw.tween_property(self, "_black_lump_alpha", 0.0, 0.6)

	# Thu recoils backward in pure terror using her scared animation!
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("scared")
	var recoil_tw := create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	recoil_tw.tween_property(girl, "position", Vector2(458, 476), 0.45)

	# Micro camera shudder
	_shake_camera(5.5, 0.40)

	await pale_tw.finished
	if not is_inside_tree():
		return

	# Drift creepy whisper over the dark river
	whisper_label.position = _entity_pos + Vector2(-130, -68)
	var w_tw := create_tween().set_parallel(true)
	w_tw.tween_property(whisper_label, "modulate:a", 0.92, 1.1)
	w_tw.tween_property(whisper_label, "position:y", _entity_pos.y - 88.0, 2.2)

	dialog.start(ENTITY_REVEAL_DIALOG)


func _sink_entity_sequence() -> void:
	stage = "after_sink"
	var sink_tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	sink_tw.tween_property(whisper_label, "modulate:a", 0.0, 0.5)
	sink_tw.tween_property(entity_sprite, "position:y", _entity_pos.y + 24.0, 1.1)
	sink_tw.tween_property(entity_sprite, "scale", Vector2(0.26, 0.12), 1.1)
	sink_tw.tween_property(entity_sprite, "modulate", Color(0.03, 0.03, 0.05, 0.0), 1.1)
	sink_tw.tween_property(entity_light, "energy", 0.0, 1.0)
	sink_tw.tween_property(cam, "position", Vector2(576, 324), 1.2)
	sink_tw.tween_property(cam, "zoom", Vector2.ONE, 1.2)

	for _k in range(3):
		_entity_ripples.append({"r": 18.0, "max_r": 135.0, "life": 0.0, "max_life": 1.4})

	await sink_tw.finished
	if not is_inside_tree():
		return

	entity_sprite.visible = false
	_show_lump = false
	girl.animated_sprite.flip_h = true
	girl.animated_sprite.play("idle")
	dialog.start(AFTER_SINK_DIALOG)


func _shake_camera(intensity: float, duration: float) -> void:
	var orig := cam.position
	var steps := int(duration / 0.04)
	for _i in range(steps):
		if not is_inside_tree():
			return
		cam.offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		await get_tree().create_timer(0.04).timeout
	if is_inside_tree():
		cam.offset = Vector2.ZERO
		cam.position = orig


func _on_exit_entered(body: Node) -> void:
	if body == girl and stage == "flee":
		_run_out_to_road()


func _run_out_to_road() -> void:
	if stage == "leaving":
		return
	stage = "leaving"
	girl.control_enabled = false
	girl.action_locked = true
	hint_label.visible = false
	girl.animated_sprite.flip_h = true
	girl.animated_sprite.play("run")
	var tw := create_tween()
	tw.tween_property(girl, "global_position", Vector2(92, 336), 0.7)
	await tw.finished
	if is_inside_tree():
		SceneTransition.change_scene("res://scenes/chapters/chapter_02/ch2_trail_return.tscn", 0.75)


class _RiverHorrorCanvas extends Node2D:
	var o: Node2D

	func _init(p_owner: Node2D) -> void:
		o = p_owner

	func _draw() -> void:
		# Expanding eerie dark ripples around the entity
		for rp in o._entity_ripples:
			var t: float = rp["life"] / rp["max_life"]
			var rad := lerpf(rp["r"], rp["max_r"], t)
			draw_set_transform(o._entity_pos + Vector2(0, 18), 0.0, Vector2(1.0, 0.36))
			draw_arc(Vector2.ZERO, rad, 0.0, TAU, 28, Color(0.02, 0.03, 0.05, (1.0 - t) * 0.78), 2.6)
			draw_arc(Vector2.ZERO, rad + 3.0, 0.0, TAU, 28, Color(0.68, 0.84, 0.98, (1.0 - t) * 0.38), 1.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Pitch-black lump bobbing in the river before morphing (human head sized)
		if o._black_lump_alpha > 0.01:
			var pulse := 0.5 + 0.5 * sin(o._time * 3.8)
			var p: Vector2 = o._entity_pos + Vector2(0, sin(o._time * 2.4) * 2.0)
			draw_set_transform(p, 0.0, Vector2(1.0, 0.68))
			draw_circle(Vector2.ZERO, 15.0 + pulse * 2.0, Color(0.01, 0.01, 0.02, 0.96 * o._black_lump_alpha))
			draw_circle(Vector2(-4, -3), 10.0, Color(0.0, 0.0, 0.0, 0.98 * o._black_lump_alpha))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			if o.stage == "wait_inspect":
				var ring_col := Color(1.0, 0.92, 0.56, 0.85) if o._hover_entity else Color(0.75, 0.88, 1.0, 0.45 + pulse * 0.35)
				draw_arc(p, 26.0 + pulse * 6.0, 0.0, TAU, 24, ring_col, 2.0)

		# Escape indicator on the left trail
		if o.stage == "flee":
			var pulse := 0.5 + 0.5 * sin(o._time * 5.0)
			var ep := Vector2(150.0 - pulse * 8.0, 340.0)
			var col := Color(1.0, 0.95, 0.55, 0.95) if o._hover_exit else Color(0.95, 0.92, 0.72, 0.65 + pulse * 0.30)
			draw_colored_polygon(PackedVector2Array([
				ep + Vector2(-24, 0),
				ep + Vector2(8, -16),
				ep + Vector2(8, 16),
			]), col)
			draw_arc(Vector2(150, 340), 34.0 + pulse * 6.0, 0.0, TAU, 24, col, 2.0)
