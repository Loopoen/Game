extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")
const PuzzleOverlay := preload("res://scripts/puzzles/puzzle_overlay.gd")

const MOM_COMFORT_DIALOG := [
	{"name": "", "text": "Về tới nhà, người bố đã ngủ yên giấc trong hơi men nồng nặc. Thu lặng lẽ bước về phía giường mình."},
	{"name": "Mẹ Thu", "text": "Ba mày vậy đấy, ổng hết xỉn thì lại bình thường thôi, không sao, mày ngủ đi mai ba mày quên liền ấy."},
	{"name": "", "text": "Thu thoáng thấy trên gương mặt mẹ đã hằn lên vài vết đỏ bầm. Có lẽ do cô bỏ chạy nên ba quay sang mẹ để trút giận… lòng cô đau thắt hối hận."},
]

const CHECK_FEET_DIALOG := [
	{"name": "Thu", "text": "Hai bàn chân trần chạy ngoài mưa rớm máu trầy xước cả lên… lạnh và rát buốt…"},
	{"name": "Thu", "text": "Để lấy chai dầu gió trên tủ đầu giường bôi vội một chút rồi đi ngủ…"},
]

const APPLY_OIL_DIALOG := [
	{"name": "", "text": "Thu vội lấy chai dầu gió xanh trên tủ đầu giường, xoa nhẹ lên những vết xước rớm máu nơi bàn chân."},
	{"name": "Thu", "text": "Hơi dầu ấm lên một chút rồi… mình mệt rã rời, chỉ muốn nằm xuống chiếc giường cũ này ngủ một giấc thôi…"},
]

const DAD_ECHO_DIALOG := [
	{"name": "Ký ức vọng lại", "text": "“RẦM!! Mày mà chạy ra khỏi nhà dám về tao đánh gãy chân!! Phải ăn vài đập mới khôn ra được!”", "name_color": Color(1.0, 0.42, 0.36), "text_color": Color(1.0, 0.80, 0.78)},
	{"name": "Thu", "text": "…Ba đã ngủ say rồi, nhưng tiếng đập cửa và tiếng quát ấy vẫn cứ văng vẳng trong đầu mình…"},
]

@onready var girl: CharacterBody2D = $Thu
@onready var mother = $MeThu
@onready var father = $BaThu
@onready var oil_bottle: Sprite2D = $Props/TuDauGiuong/OilBottle
@onready var cam: Camera2D = $Camera2D

var dialog: CanvasLayer
var puzzle_overlay: CanvasLayer
var hint_label: Label
var tooltip_label: Label
var hotspot_canvas: Node2D
var nightmare_layer: CanvasLayer
var nightmare_bg: ColorRect
var nightmare_text: Label
var hands_canvas: Node2D

var stage := "intro" # "intro", "interact", "nightmare"
var checked_feet := false
var applied_oil := false
var heard_dad_echo := false
var hovered_hotspot := ""
var _time := 0.0
var _heal_fx := 0.0

# Nightmare animation state
var _hands_active := false
var _hands_progress := 0.0
var _splash_progress := 0.0
var _splash_active := false
var _hands_data: Array[Dictionary] = []
var _hand_reach_tex: Texture2D
var _hand_grab_tex: Texture2D

var _pos_oil := Vector2(348, 262)
var _pos_bed := Vector2(216, 355)
var _pos_dad := Vector2(822, 470)
var _pos_door := Vector2(540, 560)


func _ready() -> void:
	girl.control_enabled = false
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle")

	# Father passed out sleeping quietly
	father.set_physics_process(false)
	father.animated_sprite.play("idle")

	mother.animated_sprite.flip_h = true
	mother.animated_sprite.play("talk")

	dialog = DialogBox.new()
	add_child(dialog)
	puzzle_overlay = PuzzleOverlay.new()
	add_child(puzzle_overlay)
	dialog.line_changed.connect(func(speaker: String) -> void:
		if stage == "intro" and is_instance_valid(mother) and mother.visible:
			if speaker == "Mẹ Thu":
				mother.start_talking(girl.global_position.x)
			else:
				mother.listen_warmly(girl.global_position.x)
	)
	dialog.dialog_finished.connect(_on_dialog_finished)

	hotspot_canvas = _HomeHotspotCanvas.new(self)
	hotspot_canvas.z_index = 14
	add_child(hotspot_canvas)

	_build_hud()
	_build_nightmare_overlay()

	await get_tree().create_timer(0.45).timeout
	if is_inside_tree():
		dialog.start(MOM_COMFORT_DIALOG)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 8
	add_child(hud)

	hint_label = Label.new()
	hint_label.position = Vector2(24, 18)
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.80, 0.92))
	hint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.96))
	hint_label.add_theme_constant_override("outline_size", 4)
	hint_label.visible = false
	hud.add_child(hint_label)

	tooltip_label = Label.new()
	tooltip_label.custom_minimum_size = Vector2(240, 0)
	tooltip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tooltip_label.add_theme_font_size_override("font_size", 14)
	tooltip_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.62))
	tooltip_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.04, 0.98))
	tooltip_label.add_theme_constant_override("outline_size", 4)
	tooltip_label.z_index = 30
	tooltip_label.visible = false
	add_child(tooltip_label)


func _build_nightmare_overlay() -> void:
	nightmare_layer = CanvasLayer.new()
	nightmare_layer.layer = 20
	nightmare_layer.visible = false
	add_child(nightmare_layer)

	nightmare_bg = ColorRect.new()
	nightmare_bg.color = Color(0.0, 0.0, 0.01, 0.0)
	nightmare_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	nightmare_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	nightmare_layer.add_child(nightmare_bg)

	hands_canvas = _NightmareHandsCanvas.new(self)
	hands_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	nightmare_layer.add_child(hands_canvas)

	_hand_reach_tex = load("res://assets/characters/WaterEntity/hands/hand_reach.png")
	_hand_grab_tex = load("res://assets/characters/WaterEntity/hands/hand_grab.png")

	nightmare_text = Label.new()
	nightmare_text.set_anchors_preset(Control.PRESET_CENTER)
	nightmare_text.offset_left = -420
	nightmare_text.offset_right = 420
	nightmare_text.offset_top = -70
	nightmare_text.offset_bottom = 70
	nightmare_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nightmare_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nightmare_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nightmare_text.add_theme_font_size_override("font_size", 28)
	nightmare_text.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98, 1.0))
	nightmare_text.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.98))
	nightmare_text.add_theme_constant_override("outline_size", 6)
	nightmare_text.modulate.a = 0.0
	nightmare_layer.add_child(nightmare_text)

	# 14 pixel-art grabbing ghostly hands from all directions (covering mouth, eyes, arms, legs)
	var angles := [
		-3.0, -2.55, -2.1, -1.65, -1.15, -0.68, -0.22,
		0.25, 0.72, 1.2, 1.65, 2.1, 2.55, 2.95,
	]
	for i in range(angles.size()):
		var ang: float = angles[i]
		_hands_data.append({
			"angle": ang,
			"dist_start": 680.0 + float(i % 3) * 52.0,
			"dist_end": 54.0 + float(i % 4) * 34.0,
			"scale": 1.85 + float(i % 3) * 0.42,
			"flip_v": (i % 2) == 1,
			"delay": float(i % 5) * 0.075,
			"shade": 0.78 + float(i % 3) * 0.11,
		})


func _update_hint() -> void:
	if not checked_feet:
		hint_label.text = "Point & Click: [1] Click vào bàn chân Thu để kiểm tra vết rớm máu"
	elif not applied_oil:
		hint_label.text = "Point & Click: [2] Click vào chai dầu gió xanh trên tủ đầu giường để bôi lên chân"
	else:
		hint_label.text = "Point & Click: [3] Click vào chiếc giường cũ bên trái để nằm nghỉ (hoặc kiểm tra phía bố / cửa)"
	hint_label.visible = true


func _on_dialog_finished() -> void:
	if stage == "intro":
		stage = "interact"
		# Mom walks away naturally toward the kitchen doorway
		mother.animated_sprite.flip_h = false
		mother.animated_sprite.play("walk")
		var tw := create_tween().set_parallel(true)
		tw.tween_property(mother, "position", Vector2(540, 272), 1.35)
		tw.tween_property(mother, "modulate:a", 0.0, 1.1).set_delay(0.25)
		tw.finished.connect(func() -> void:
			if is_instance_valid(mother):
				mother.visible = false
		)
		girl.control_enabled = true
		_update_hint()
	elif stage == "interact":
		girl.animated_sprite.play("idle")
		girl.control_enabled = true
		_update_hint()


func _get_feet_pos() -> Vector2:
	return girl.global_position + Vector2(0, 44)


func _detect_hovered_hotspot(mp: Vector2) -> String:
	if not checked_feet and mp.distance_to(_get_feet_pos()) <= 46.0:
		return "feet"
	if not applied_oil and mp.distance_to(_pos_oil) <= 44.0:
		return "oil"
	if mp.distance_to(_pos_bed) <= 78.0:
		return "bed"
	if mp.distance_to(_pos_dad) <= 64.0 or mp.distance_to(_pos_door) <= 58.0:
		return "dad_echo"
	if checked_feet and mp.distance_to(_get_feet_pos()) <= 40.0 and not applied_oil:
		return "feet"
	return ""


func _process(delta: float) -> void:
	_time += delta
	if _heal_fx > 0.0:
		_heal_fx = maxf(_heal_fx - delta, 0.0)

	if stage == "interact" and not dialog.visible and girl.control_enabled:
		var mp := get_global_mouse_position()
		hovered_hotspot = _detect_hovered_hotspot(mp)
		match hovered_hotspot:
			"feet":
				tooltip_label.text = "[Click] Kiểm tra bàn chân rớm máu"
				tooltip_label.position = _get_feet_pos() + Vector2(-120, -68)
				tooltip_label.visible = true
			"oil":
				tooltip_label.text = "[Click] Lấy & bôi dầu gió"
				tooltip_label.position = _pos_oil + Vector2(-120, -52)
				tooltip_label.visible = true
			"bed":
				tooltip_label.text = "[Click] Nằm xuống giường đi ngủ" if applied_oil else "[Click] Giường cũ (cần bôi dầu trước)"
				tooltip_label.position = _pos_bed + Vector2(-120, -86)
				tooltip_label.visible = true
			"dad_echo":
				tooltip_label.text = "[Click] Lắng nghe tiếng động / nhìn phía bố"
				tooltip_label.position = mp + Vector2(-120, -44)
				tooltip_label.visible = true
			_:
				tooltip_label.visible = false
	else:
		hovered_hotspot = ""
		tooltip_label.visible = false

	hotspot_canvas.queue_redraw()
	if nightmare_layer.visible:
		hands_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if stage != "interact" or dialog.visible or not girl.control_enabled:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var hs := _detect_hovered_hotspot(get_global_mouse_position())
		if not hs.is_empty():
			get_viewport().set_input_as_handled()
			_activate_hotspot(hs)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
			get_viewport().set_input_as_handled()
			if not checked_feet:
				_activate_hotspot("feet")
			elif not applied_oil:
				_activate_hotspot("oil")
			else:
				_activate_hotspot("bed")


func _activate_hotspot(hs: String) -> void:
	match hs:
		"feet":
			checked_feet = true
			girl.control_enabled = false
			girl.animated_sprite.flip_h = false
			girl.animated_sprite.play("inspect_body")
			girl.animated_sprite.pause()
			girl.animated_sprite.frame = 0
			dialog.start(CHECK_FEET_DIALOG)
		"oil":
			if not checked_feet:
				checked_feet = true
			applied_oil = true
			girl.control_enabled = false
			oil_bottle.visible = false
			_heal_fx = 1.4
			girl.animated_sprite.flip_h = false
			girl.animated_sprite.play("inspect_body")
			dialog.start(APPLY_OIL_DIALOG)
		"dad_echo":
			heard_dad_echo = true
			girl.control_enabled = false
			_shake_camera(7.5, 0.32)
			dialog.start(DAD_ECHO_DIALOG)
		"bed":
			if not applied_oil:
				girl.control_enabled = false
				dialog.start([{"name": "Thu", "text": "Bàn chân vẫn rớm máu rát quá… mình phải kiểm tra chân và lấy chai dầu gió trên tủ đầu giường bôi trước đã."}])
			else:
				_begin_sleep_and_nightmare()


func _begin_sleep_and_nightmare() -> void:
	stage = "nightmare"
	girl.control_enabled = false
	girl.action_locked = true
	hint_label.visible = false
	tooltip_label.visible = false

	# Walk Thu up to the old wooden bed and lie down
	girl.animated_sprite.flip_h = true
	girl.animated_sprite.play("walk")
	var walk_tw := create_tween()
	walk_tw.tween_property(girl, "position", Vector2(288, 376), 0.75)
	await walk_tw.finished
	if not is_inside_tree():
		return

	# Climb onto the woven mat on top of the old wooden bed (above GiuongGo in render order!)
	var thu_shadow := girl.get_node_or_null("Shadow")
	if thu_shadow:
		thu_shadow.visible = false
	var thu_col := girl.get_node_or_null("CollisionShape2D")
	if thu_col:
		thu_col.set_deferred("disabled", true)
	girl.z_index = 4
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("sleep")
	var bed_tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	bed_tw.tween_property(girl, "position", Vector2(224, 306), 0.55)
	await bed_tw.finished
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.65).timeout
	if not is_inside_tree():
		return

	# Fade into dark nightmare overlay
	nightmare_layer.visible = true
	var dark_tw := create_tween()
	dark_tw.tween_property(nightmare_bg, "color:a", 0.94, 1.5)
	await dark_tw.finished
	if not is_inside_tree():
		return

	# Iconic chilling beats
	await _flash_nightmare_line("Cô quên đi chuyện vừa ban nãy.", 1.7, 26, Color(0.86, 0.88, 0.94))
	await _flash_nightmare_line("Nhưng không sao.", 1.35, 28, Color(0.86, 0.88, 0.94))
	await _flash_nightmare_line("Nó không quên.", 1.55, 32, Color(0.92, 0.96, 1.0))
	await _flash_nightmare_line("Đêm nay", 0.95, 34, Color(0.84, 0.92, 1.0))
	await _flash_nightmare_line("Nó", 0.70, 42, Color(0.95, 0.98, 1.0))
	await _flash_nightmare_line("Đón", 0.70, 46, Color(0.95, 0.98, 1.0))
	await _flash_nightmare_line("Cô", 1.0, 56, Color(0.96, 0.28, 0.28))
	if not is_inside_tree():
		return

	# Thu giằng co với những bàn tay ma quấn lấy người
	await _run_hand_puzzle()
	if not is_inside_tree():
		return

	# MANY GHOSTLY HANDS LUNGE IN TO GRAB AND PULL HER DOWN!
	_hands_active = true
	_hands_progress = 0.0
	nightmare_text.text = "Vừa nằm xuống, liền có rất nhiều bàn tay kéo nhấn cô xuống giường…\nCái bịt miệng, cái bịt mắt, cái kéo tay, cái kéo chân!!"
	nightmare_text.add_theme_font_size_override("font_size", 22)
	nightmare_text.add_theme_color_override("font_color", Color(0.96, 0.96, 0.98))
	nightmare_text.modulate.a = 0.0

	var grab_tw := create_tween().set_parallel(true)
	grab_tw.tween_property(self, "_hands_progress", 1.0, 1.85).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	grab_tw.tween_property(nightmare_text, "modulate:a", 1.0, 0.45)
	grab_tw.tween_property(nightmare_bg, "color:a", 1.0, 1.4)
	_shake_camera(10.0, 1.85)

	await grab_tw.finished
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.85).timeout
	if not is_inside_tree():
		return

	# BÕM!! Falling into the dark spirit realm
	_hands_active = false
	_splash_active = true
	_splash_progress = 0.0
	nightmare_text.text = "BÕM!"
	nightmare_text.add_theme_font_size_override("font_size", 64)
	nightmare_text.add_theme_color_override("font_color", Color(0.78, 0.92, 1.0))
	nightmare_text.modulate.a = 1.0
	_shake_camera(12.0, 0.35)

	var splash_tw := create_tween().set_parallel(true)
	splash_tw.tween_property(self, "_splash_progress", 1.0, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	splash_tw.tween_property(nightmare_text, "modulate:a", 0.0, 1.2).set_delay(0.55)
	await splash_tw.finished
	if not is_inside_tree():
		return

	_splash_active = false
	await _flash_nightmare_line("Cô rơi vào một màn đêm kỳ lạ…", 1.85, 28, Color(0.75, 0.88, 1.0))
	if is_inside_tree():
		SceneTransition.change_scene("res://scenes/chapters/chapter_02/ch2_crossroads.tscn", 0.9)


func _run_hand_puzzle() -> void:
	if not puzzle_overlay:
		return
	puzzle_overlay.open({
		"kind": "sequence",
		"theme": "nightmare",
		"badge_text": "ÁC MỘNG",
		"can_close": false,
		"title": "Giằng khỏi bàn tay nó",
		"subtitle": "Sáu lần bàn tay lóe lên trong bóng tối (có bàn tay lóe lại lần nữa). Chúng đang bò lên giường — nhớ thật kỹ rồi nhấn lại đúng thứ tự để giằng ra!",
		"clue": "“Nó không vội… Nó nhớ từng bàn tay đã chạm vào cô. Và nó vẫn đang chờ bàn tay cuối cùng.”",
		"symbols": [
			{"label": "MIỆNG", "color": Color(0.95, 0.52, 0.45)},
			{"label": "MẮT", "color": Color(0.62, 0.78, 1.0)},
			{"label": "TAY", "color": Color(0.98, 0.86, 0.50)},
			{"label": "CHÂN", "color": Color(0.62, 0.90, 0.72)},
		],
		"solution": [2, 0, 3, 1, 2, 0],
		"flash_duration": 0.46,
		"gap_duration": 0.18,
		"watch_text": "Chúng đang bò tới… Ghi nhớ thứ tự từng bàn tay lóe sáng…",
		"input_text": "Chúng sắp chạm vào em! Nhấn lại đúng thứ tự để giằng ra!",
		"wrong_text": "Những ngón tay siết chặt hơn, lạnh buốt… Nhìn lại thứ tự đi!",
		"success_text": "Thu vùng mạnh một cái — các bàn tay khựng lại trong chốc lát…",
	})
	await puzzle_overlay.solved


func _flash_nightmare_line(txt: String, hold_sec: float, font_sz: int, col: Color) -> void:
	if not is_inside_tree():
		return
	nightmare_text.text = txt
	nightmare_text.add_theme_font_size_override("font_size", font_sz)
	nightmare_text.add_theme_color_override("font_color", col)
	nightmare_text.modulate.a = 0.0
	var tw_in := create_tween()
	tw_in.tween_property(nightmare_text, "modulate:a", 1.0, 0.35)
	await tw_in.finished
	if not is_inside_tree():
		return
	await get_tree().create_timer(hold_sec).timeout
	if not is_inside_tree():
		return
	var tw_out := create_tween()
	tw_out.tween_property(nightmare_text, "modulate:a", 0.0, 0.35)
	await tw_out.finished


func _shake_camera(intensity: float, duration: float) -> void:
	var steps := int(duration / 0.04)
	for _i in range(steps):
		if not is_inside_tree():
			return
		cam.offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		await get_tree().create_timer(0.04).timeout
	if is_inside_tree():
		cam.offset = Vector2.ZERO


class _HomeHotspotCanvas extends Node2D:
	var o: Node2D

	func _init(p_owner: Node2D) -> void:
		o = p_owner

	func _draw() -> void:
		# Subtle sleeping Zzz above father
		if o.stage != "nightmare":
			var z_prog: float = fmod(float(o._time) * 0.55, 1.0)
			var z_pos: Vector2 = o._pos_dad + Vector2(18.0 + z_prog * 14.0, -34.0 - z_prog * 26.0)
			draw_circle(z_pos, 2.5, Color(0.72, 0.76, 0.86, sin(z_prog * PI) * 0.55))

		# Mint healing shimmer around Thu's feet after applying oil
		if o._heal_fx > 0.0:
			var t: float = 1.0 - (float(o._heal_fx) / 1.4)
			var fp: Vector2 = o._get_feet_pos()
			draw_set_transform(fp, 0.0, Vector2(1.0, 0.45))
			draw_arc(Vector2.ZERO, 14.0 + t * 36.0, 0.0, TAU, 24, Color(0.45, 0.96, 0.65, (1.0 - t) * 0.85), 2.5)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		if o.stage != "interact" or o.dialog.visible:
			return

		var pulse: float = 0.5 + 0.5 * sin(float(o._time) * 4.2)
		# Highlight next objective hotspot cleanly
		if not o.checked_feet:
			var fp: Vector2 = o._get_feet_pos()
			var col := Color(1.0, 0.45, 0.42, 0.95) if o.hovered_hotspot == "feet" else Color(1.0, 0.52, 0.48, 0.50 + pulse * 0.35)
			draw_set_transform(fp, 0.0, Vector2(1.0, 0.48))
			draw_arc(Vector2.ZERO, 20.0 + pulse * 6.0, 0.0, TAU, 24, col, 2.2)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif not o.applied_oil:
			var op: Vector2 = o._pos_oil
			var col := Color(0.55, 1.0, 0.72, 0.95) if o.hovered_hotspot == "oil" else Color(0.48, 0.95, 0.68, 0.55 + pulse * 0.35)
			draw_arc(op, 18.0 + pulse * 6.0, 0.0, TAU, 24, col, 2.2)
		else:
			var bp: Vector2 = o._pos_bed
			var col := Color(1.0, 0.94, 0.56, 0.95) if o.hovered_hotspot == "bed" else Color(1.0, 0.88, 0.46, 0.48 + pulse * 0.35)
			draw_set_transform(bp, 0.0, Vector2(1.0, 0.65))
			draw_arc(Vector2.ZERO, 48.0 + pulse * 8.0, 0.0, TAU, 28, col, 2.4)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Subtle hover ring on father/door echo hotspot
		if o.hovered_hotspot == "dad_echo":
			draw_arc(o.get_global_mouse_position(), 22.0, 0.0, TAU, 20, Color(0.95, 0.45, 0.42, 0.7), 1.8)


class _NightmareHandsCanvas extends Node2D:
	var o: Node2D

	func _init(p_owner: Node2D) -> void:
		o = p_owner

	func _draw() -> void:
		var center := Vector2(576.0, 324.0)

		if o._hands_active and o._hand_reach_tex and o._hand_grab_tex:
			for idx in range(o._hands_data.size()):
				var h: Dictionary = o._hands_data[idx]
				var p: float = clampf((float(o._hands_progress) - float(h["delay"])) / maxf(0.1, 1.0 - float(h["delay"])), 0.0, 1.0)
				if p <= 0.0:
					continue
				var ang: float = float(h["angle"])
				var dir := Vector2(cos(ang), sin(ang))
				var tip_dist: float = lerpf(float(h["dist_start"]), float(h["dist_end"]), p)
				var sc: float = float(h["scale"])
				var s: float = float(h["shade"])
				var grab: bool = p >= 0.72
				var tex: Texture2D = o._hand_grab_tex if grab else o._hand_reach_tex
				var tremor: float = sin(float(o._time) * 30.0 + float(idx) * 1.7) * (2.5 if grab else 1.0)
				var pos := center + dir * (tip_dist + tremor)
				# Point pixel sprite (+X = fingertips) inward toward center (angle + PI)
				var sy: float = -sc if bool(h["flip_v"]) else sc
				draw_set_transform(pos, ang + PI, Vector2(sc, sy))
				# Long trailing dark pixel sleeve behind the forearm so arm connects cleanly to screen edge
				var sleeve_dark := Color(0.07 * s, 0.07 * s, 0.11 * s, 0.96)
				var sleeve_outline := Color(0.03, 0.02, 0.05, 0.98)
				draw_rect(Rect2(-420.0, -9.0, 365.0, 18.0), sleeve_outline)
				draw_rect(Rect2(-420.0, -7.0, 365.0, 14.0), sleeve_dark)
				# Crisp pixel-art ghostly hand (anchored near fingertips at right edge of 128x56 sprite)
				var tint := Color(s, s * 1.02, minf(1.0, s * 1.06), 0.98)
				draw_texture(tex, Vector2(-118.0, -28.0), tint)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		if o._splash_active:
			# Chunky pixel-art stepped concentric water ripples for "BÕM!"
			var t: float = float(o._splash_progress)
			var pix := 4.0
			for k in range(4):
				var kt: float = clampf(t * 1.25 - float(k) * 0.16, 0.0, 1.0)
				if kt <= 0.0:
					continue
				var rx: float = 22.0 + kt * (240.0 + float(k) * 95.0)
				var ry: float = rx * 0.44
				var alpha: float = (1.0 - kt) * 0.82
				var col := Color(0.74, 0.88, 1.0, alpha)
				var dark := Color(0.08, 0.10, 0.16, alpha * 0.85)
				var steps := int(clampf(rx * 0.48, 24.0, 96.0))
				for i in range(steps):
					var a := float(i) / float(steps) * TAU
					var px := floorf((center.x + cos(a) * rx) / pix) * pix
					var py := floorf((center.y + sin(a) * ry) / pix) * pix
					draw_rect(Rect2(px, py + pix, pix, pix), dark)
					draw_rect(Rect2(px, py, pix, pix), col)
