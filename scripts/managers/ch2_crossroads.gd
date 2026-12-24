extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")
const PuzzleOverlay := preload("res://scripts/puzzles/puzzle_overlay.gd")

const PATH_CLUE_DIALOG := {
	"left": [
		{"name": "Thu", "text": "Lối Trái… trên vỏ cây có ai khắc hình vầng trăng bạc khuyết nửa. Rồi… ủa, sao mình lại đứng trước phiến đá này nữa rồi?!"},
	],
	"center": [
		{"name": "Thu", "text": "Lối Giữa… sương mù đặc quánh, lạnh buốt. Trong làn sương có tiếng thì thầm: “Sương… nuốt lối…”. Ủa?! Lại quay về đây rồi!"},
	],
	"right": [
		{"name": "Thu", "text": "Lối Phải… một đốm lửa vàng nhỏ như đèn lồng vụt tắt, để lại câu thì thầm: “Lửa… sưởi ấm…”. Ủa, sao lại về đúng chỗ cũ rồi?!"},
	],
}

const ALL_PATHS_DIALOG := [
	{"name": "Thu", "text": "Ba ngả đường đều quay về đúng phiến đá này… Trên mặt đá có bốn vòng ký hiệu đang phát sáng! Có lẽ mình phải giải mã nó mới ra được."},
]

const STONE_HINT_DIALOG := [
	{"name": "Thu", "text": "Trên phiến đá có bốn vòng ký hiệu lờ mờ… Mình còn chưa đi hết ba ngả đường, chưa đọc được câu đố trên đá."},
]

const INTRO_DIALOG := [
	{"name": "Thu", "text": "Ư… đây là đâu vậy? Không còn mưa nữa… chỉ toàn sương lạnh và ba ngả đường tối om…"},
	{"name": "Thu", "text": "Mình phải tìm đường thoát khỏi chỗ này… thử đi một lối xem sao…"},
]

const PHONG_MEET_DIALOG := [
	{"name": "", "text": "Từ sâu trong màn sương lạnh phía trước, một đốm sáng vàng ấm áp từ chiếc đèn lồng cũ chậm rãi tiến lại gần…"},
	{"name": "", "text": "Một chàng thanh niên dáng cao gầy, làn da tái nhợt, mái tóc đen gọn gàng trong bộ áo sơ mi trắng và quần tây đen bước ra khỏi sương mù."},
	{"name": "Phong", "text": "Một người sống… sao lại lạc vào ngã ba thế giới linh hồn thế này?", "name_color": Color(0.75, 0.88, 1.0)},
	{"name": "Thu", "text": "Anh… anh là ai? Em chạy mãi lối nào cũng quay lại đúng hòn đá này… làm ơn chỉ đường cho em về nhà!"},
	{"name": "Phong", "text": "Tôi là Phong. Em đã gọi thứ dưới sông kia lên… chính nó đã kéo em xuống đây. Cả ba ngả đường này chỉ là vòng lặp giam chân em lại thôi.", "name_color": Color(0.75, 0.88, 1.0)},
	{"name": "Phong", "text": "Ánh đèn lồng này mở được lối thoát khỏi màn sương. Nếu em tin tôi… hãy đi theo tôi.", "name_color": Color(0.75, 0.88, 1.0)},
]

const HESITATE_DIALOG := [
	{"name": "Thu", "text": "Nhưng… em không quen anh… sao em biết anh không giống thứ dưới sông kia?"},
	{"name": "Phong", "text": "Nếu tôi muốn hại em, tôi đã không mang đèn tới đây. Thứ dưới sông sắp tìm thấy em rồi… trong màn đêm này, ngoài ánh đèn của tôi ra không còn lối nào khác đâu.", "name_color": Color(0.75, 0.88, 1.0)},
]

const FOLLOW_DIALOG := [
	{"name": "Thu", "text": "Em… em tin anh. Xin anh hãy dẫn em ra khỏi đây…"},
	{"name": "Phong", "text": "Được. Đi sát bên ánh đèn, tuyệt đối đừng ngoái đầu nhìn lại phía sau.", "name_color": Color(0.75, 0.88, 1.0)},
]

@onready var girl: CharacterBody2D = $Thu
@onready var phong: Node2D = $Phong
@onready var cam: Camera2D = $Camera2D

var dialog: CanvasLayer
var puzzle_overlay: CanvasLayer
var guide_canvas: Node2D
var hint_label: Label
var mist_flash: ColorRect
var choice_panel: PanelContainer
var btn_trust: Button
var btn_hesitate: Button
var ending_panel: ColorRect

var stage := "intro" # "intro", "explore", "looping", "stone_hint", "stone_puzzle", "phong_arrive", "choice", "hesitate", "follow", "ending"
var loop_count := 0
var asked_hesitate := false
var hovered_path := ""
var hovered_stone := false
var visited_paths := {}
var _time := 0.0

var _spawn_pos := Vector2(576, 515)
var _stone_pos := Vector2(576, 382)
var _path_spots := {
	"left": {"pos": Vector2(165, 365), "label": "Lối Trái ←"},
	"center": {"pos": Vector2(576, 222), "label": "↑ Lối Giữa"},
	"right": {"pos": Vector2(987, 365), "label": "Lối Phải →"},
}


func _ready() -> void:
	girl.control_enabled = false
	girl.position = _spawn_pos
	girl.animated_sprite.play("idle_back")
	phong.visible = false

	$PathLeft.body_entered.connect(func(b: Node) -> void: _on_path_entered(b, "left"))
	$PathCenter.body_entered.connect(func(b: Node) -> void: _on_path_entered(b, "center"))
	$PathRight.body_entered.connect(func(b: Node) -> void: _on_path_entered(b, "right"))

	dialog = DialogBox.new()
	add_child(dialog)
	dialog.line_changed.connect(_on_dialog_line_changed)
	dialog.dialog_finished.connect(_on_dialog_finished)

	puzzle_overlay = PuzzleOverlay.new()
	add_child(puzzle_overlay)
	puzzle_overlay.solved.connect(_on_stone_puzzle_solved)
	puzzle_overlay.closed.connect(_on_stone_puzzle_closed)

	guide_canvas = _CrossroadsCanvas.new(self)
	guide_canvas.z_index = 14
	add_child(guide_canvas)

	_build_ui()

	await get_tree().create_timer(0.55).timeout
	if is_inside_tree():
		dialog.start(INTRO_DIALOG)


func _build_ui() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 8
	add_child(hud)

	hint_label = Label.new()
	hint_label.position = Vector2(24, 18)
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color(0.84, 0.92, 1.0, 0.92))
	hint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 0.96))
	hint_label.add_theme_constant_override("outline_size", 4)
	hint_label.visible = false
	hud.add_child(hint_label)

	# Mist loop transition overlay
	var fx_layer := CanvasLayer.new()
	fx_layer.layer = 15
	add_child(fx_layer)

	mist_flash = ColorRect.new()
	mist_flash.color = Color(0.06, 0.09, 0.14, 0.0)
	mist_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	mist_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(mist_flash)

	# Interactive Choice Panel when meeting Phong
	var choice_layer := CanvasLayer.new()
	choice_layer.layer = 16
	add_child(choice_layer)

	choice_panel = PanelContainer.new()
	choice_panel.set_anchors_preset(Control.PRESET_CENTER)
	choice_panel.offset_left = -240
	choice_panel.offset_right = 240
	choice_panel.offset_top = 40
	choice_panel.offset_bottom = 185
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color(0.04, 0.06, 0.11, 0.92)
	pstyle.border_color = Color(0.75, 0.86, 1.0, 0.85)
	pstyle.set_border_width_all(2)
	pstyle.set_corner_radius_all(10)
	pstyle.set_content_margin_all(16)
	choice_panel.add_theme_stylebox_override("panel", pstyle)
	choice_panel.visible = false
	choice_layer.add_child(choice_panel)

	var cvbox := VBoxContainer.new()
	cvbox.add_theme_constant_override("separation", 10)
	choice_panel.add_child(cvbox)

	var ctitle := Label.new()
	ctitle.text = "Thu sẽ lựa chọn thế nào?"
	ctitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctitle.add_theme_font_size_override("font_size", 17)
	ctitle.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	cvbox.add_child(ctitle)

	btn_trust = _make_choice_button("Tin tưởng và đi theo Phong")
	btn_trust.pressed.connect(_on_choose_trust)
	cvbox.add_child(btn_trust)

	btn_hesitate = _make_choice_button("Do dự — hỏi anh ta là ai")
	btn_hesitate.pressed.connect(_on_choose_hesitate)
	cvbox.add_child(btn_hesitate)

	# Ending overlay card
	var end_layer := CanvasLayer.new()
	end_layer.layer = 18
	add_child(end_layer)

	ending_panel = ColorRect.new()
	ending_panel.color = Color(0.01, 0.02, 0.05, 0.78)
	ending_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ending_panel.modulate.a = 0.0
	ending_panel.visible = false
	end_layer.add_child(ending_panel)

	var evbox := VBoxContainer.new()
	evbox.set_anchors_preset(Control.PRESET_CENTER)
	evbox.offset_left = -360
	evbox.offset_right = 360
	evbox.offset_top = -120
	evbox.offset_bottom = 120
	evbox.alignment = BoxContainer.ALIGNMENT_CENTER
	evbox.add_theme_constant_override("separation", 14)
	ending_panel.add_child(evbox)

	var etitle := Label.new()
	etitle.text = "— Hết Chương 2 —"
	etitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etitle.add_theme_font_size_override("font_size", 34)
	etitle.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85))
	evbox.add_child(etitle)

	var esub := Label.new()
	esub.text = "\"Giữa ngã ba thế giới linh hồn, ánh đèn lồng cũ của Phong là tia sáng duy nhất dẫn lối cho Thu...\""
	esub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	esub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	esub.add_theme_font_size_override("font_size", 18)
	esub.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	evbox.add_child(esub)

	var ereplay := Label.new()
	ereplay.text = "[Nhấn R để chơi lại Chương 2]   |   [Nhấn M để về đầu Chương 1]"
	ereplay.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ereplay.add_theme_font_size_override("font_size", 15)
	ereplay.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85, 0.80))
	evbox.add_child(ereplay)


func _make_choice_button(txt: String) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.custom_minimum_size = Vector2(0, 38)
	btn.add_theme_font_size_override("font_size", 16)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.10, 0.14, 0.24, 0.92)
	normal.border_color = Color(0.55, 0.72, 0.95, 0.75)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.20, 0.28, 0.44, 0.96)
	hover.border_color = Color(1.0, 0.90, 0.55, 0.95)
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	return btn


func _update_explore_hint() -> void:
	if visited_paths.size() < 3:
		hint_label.text = "Ngã ba linh hồn — Đi tìm manh mối ở ba ngả đường (%d/3) — Click chọn lối hoặc di chuyển WASD / Mũi tên" % visited_paths.size()
	else:
		hint_label.text = "Đã đi hết ba ngả đường — Click vào phiến đá giữa ngã ba (hoặc nhấn E) để giải câu đố!"
	hint_label.visible = true


func _process(delta: float) -> void:
	_time += delta
	if stage == "explore" and not dialog.visible and girl.control_enabled:
		var mp := get_global_mouse_position()
		hovered_path = ""
		hovered_stone = false
		for key in _path_spots:
			if mp.distance_to(_path_spots[key]["pos"]) <= 72.0:
				hovered_path = key
				break
		if hovered_path == "" and mp.distance_to(_stone_pos) <= 82.0:
			hovered_stone = true
	else:
		hovered_path = ""
		hovered_stone = false

	guide_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if stage == "ending":
		if event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode == KEY_R:
				stage = "leaving"
				SceneTransition.start_chapter_02()
			elif event.physical_keycode == KEY_M:
				stage = "leaving"
				SceneTransition.reset_chapter_01()
				SceneTransition.change_scene("res://scenes/chapters/chapter_01/kitten.tscn", 0.8)
		return

	if puzzle_overlay and puzzle_overlay.is_open():
		return
	if stage != "explore" or dialog.visible or not girl.control_enabled:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mp := get_global_mouse_position()
		for key in _path_spots:
			if mp.distance_to(_path_spots[key]["pos"]) <= 78.0:
				get_viewport().set_input_as_handled()
				_walk_down_path_and_loop(key)
				return
		if mp.distance_to(_stone_pos) <= 86.0:
			get_viewport().set_input_as_handled()
			_on_stone_interacted()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_E, KEY_SPACE, KEY_ENTER] and visited_paths.size() >= 3:
			get_viewport().set_input_as_handled()
			_on_stone_interacted()


func _on_stone_interacted() -> void:
	if stage != "explore" or dialog.visible or not girl.control_enabled:
		return
	if visited_paths.size() < 3:
		stage = "stone_hint"
		girl.control_enabled = false
		girl.velocity = Vector2.ZERO
		girl.animated_sprite.play("scared")
		hint_label.visible = false
		dialog.start(STONE_HINT_DIALOG)
		return
	_open_stone_puzzle()


func _open_stone_puzzle() -> void:
	if not puzzle_overlay or puzzle_overlay.is_open():
		return
	stage = "stone_puzzle"
	girl.control_enabled = false
	girl.action_locked = true
	girl.velocity = Vector2.ZERO
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle")
	hint_label.visible = false
	puzzle_overlay.open({
		"kind": "lock",
		"theme": "stone",
		"badge_text": "BIA ĐÁ NGÃ BA",
		"can_close": true,
		"show_names": false,
		"title": "Phiến đá ngã ba âm",
		"subtitle": "Bốn vòng đá run lên như có vật gì cựa quậy. Chỉ 4 trong 6 ký hiệu là đúng — theo thứ tự lời khắc đã ố máu.",
		"clue": "“Kẻ chưa một lần chớp mắt, từ đáy sông đen trồi lên, đứng trước,\nKẻ nuốt chửng mọi lối đi, không để lại dấu chân, đứng thứ hai,\nKẻ bị xé nát, chỉ còn một mảnh trên trời, đứng thứ ba,\nKẻ sưởi ấm lữ khách rồi thiêu rụi họ trong đêm, đứng cuối.”",
		"symbols": [
			{"label": "Trăng khuyết", "icon": "moon", "color": Color(0.82, 0.88, 1.0)},
			{"label": "Sương mù", "icon": "mist", "color": Color(0.62, 0.78, 0.92)},
			{"label": "Lửa", "icon": "flame", "color": Color(1.0, 0.72, 0.30)},
			{"label": "Giọt nước", "icon": "water", "color": Color(0.32, 0.58, 0.84)},
			{"label": "Con mắt", "icon": "eye", "color": Color(0.88, 0.40, 0.40)},
			{"label": "Chiếc lá", "icon": "leaf", "color": Color(0.55, 0.85, 0.55)},
		],
		"solution": [4, 1, 0, 2],
		"primary_text": "Chạm vào phiến đá",
		"hints": [
			"Ký hiệu đầu tiên là con mắt — kẻ đã không rời mắt khỏi em từ dưới dòng sông đen.",
			"Hai ký hiệu kế tiếp là sương mù và vầng trăng khuyết.",
			"Ký hiệu cuối cùng là ngọn lửa.",
			"Hai ký hiệu thừa (giọt nước, chiếc lá) không được dùng.",
		],
		"wrong_text": "Phiến đá rung lên, bốn vòng ký hiệu nghiến vào nhau rồi im bặt… Dưới mặt đá, có tiếng gì đó cào nhẹ.",
		"success_text": "Phiến đá nứt toác — bốn vòng ký hiệu khép vào nhau, màn sương trước lối giữa tách ra như một cái miệng đang mở!",
	})


func _on_stone_puzzle_solved() -> void:
	if stage != "stone_puzzle":
		return
	_summon_phong_sequence()


func _on_stone_puzzle_closed() -> void:
	if stage != "stone_puzzle":
		return
	stage = "explore"
	girl.action_locked = false
	girl.control_enabled = true
	_update_explore_hint()


func _on_path_entered(body: Node, path_key: String) -> void:
	if body == girl and stage == "explore" and not dialog.visible:
		_walk_down_path_and_loop(path_key)


func _walk_down_path_and_loop(path_key: String) -> void:
	if stage != "explore":
		return
	stage = "looping"
	girl.control_enabled = false
	girl.action_locked = true
	hint_label.visible = false

	# Follow the actual dirt road waypoints around the blocked center stone!
	var waypoints: Array[Vector2] = []
	if path_key == "left":
		waypoints = [Vector2(455, 425), Vector2(245, 378), Vector2(70, 355)]
	elif path_key == "right":
		waypoints = [Vector2(698, 425), Vector2(885, 382), Vector2(1082, 355)]
	else:
		# Curve cleanly around the left dirt track beside the center stone into the misty center trail
		waypoints = [Vector2(486, 412), Vector2(525, 300), Vector2(576, 175)]

	var total_dur := 0.0
	for i in range(waypoints.size()):
		var wp: Vector2 = waypoints[i]
		var prev: Vector2 = girl.global_position
		var seg_d := prev.distance_to(wp)
		if seg_d < 6.0:
			continue
		var seg_dur := clampf(seg_d / 225.0, 0.18, 0.9)
		total_dur += seg_dur
		var dx := wp.x - prev.x
		var dy := wp.y - prev.y
		if absf(dy) > absf(dx) * 1.15 and dy < 0.0:
			girl.animated_sprite.flip_h = false
			girl.animated_sprite.play("run_up")
		else:
			girl.animated_sprite.flip_h = dx < 0.0
			girl.animated_sprite.play("run")

		var seg_tw := create_tween().set_parallel(true)
		seg_tw.tween_property(girl, "global_position", wp, seg_dur)
		if i == waypoints.size() - 1:
			seg_tw.tween_property(mist_flash, "color:a", 0.96, maxf(0.35, seg_dur * 0.85))
		await seg_tw.finished
		if not is_inside_tree():
			return

	if mist_flash.color.a < 0.9:
		var m_tw := create_tween()
		m_tw.tween_property(mist_flash, "color:a", 0.96, 0.35)
		await m_tw.finished
		if not is_inside_tree():
			return

	# Snap back to the EXACT same crossroads center — uncanny endless loop!
	var first_visit: bool = not visited_paths.has(path_key)
	visited_paths[path_key] = true
	loop_count += 1
	girl.position = _spawn_pos
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle_back")

	var clear_tw := create_tween()
	clear_tw.tween_property(mist_flash, "color:a", 0.0, 0.65)
	await clear_tw.finished
	if not is_inside_tree():
		return

	if first_visit and PATH_CLUE_DIALOG.has(path_key):
		var lines: Array = PATH_CLUE_DIALOG[path_key].duplicate()
		if visited_paths.size() >= 3:
			lines.append_array(ALL_PATHS_DIALOG)
		dialog.start(lines)
	elif loop_count == 1:
		dialog.start([{"name": "Thu", "text": "Ủa… rõ ràng mình vừa rẽ đi lối đó mà… sao lại quay về đúng ngay phiến đá ngã ba này nữa?!"}])
	elif loop_count == 2:
		girl.animated_sprite.play("scared")
		dialog.start([{"name": "Thu", "text": "Không thể nào… đổi hướng khác rồi mà vẫn quay lại chỗ cũ?! Sương mù xung quanh cứ đặc quánh lại… mình bị lạc mất rồi…"}])
	else:
		girl.animated_sprite.play("scared")
		dialog.start([{"name": "Thu", "text": "Lại quay về đây nữa… Mình phải nhìn kỹ các ký hiệu trên phiến đá mới được."}])


func _on_dialog_line_changed(speaker: String) -> void:
	if not phong.visible:
		return
	if speaker == "Phong":
		phong.play_talk()
	elif speaker == "Thu":
		phong.listen_calmly()
	else:
		phong.play_idle()


func _on_dialog_finished() -> void:
	if stage == "intro":
		stage = "explore"
		girl.action_locked = false
		girl.control_enabled = true
		_update_explore_hint()
	elif stage == "looping":
		stage = "explore"
		girl.action_locked = false
		girl.control_enabled = true
		_update_explore_hint()
	elif stage == "stone_hint":
		stage = "explore"
		girl.animated_sprite.play("idle")
		girl.control_enabled = true
		_update_explore_hint()
	elif stage == "phong_arrive":
		phong.play_idle()
		stage = "choice"
		choice_panel.visible = true
	elif stage == "hesitate":
		phong.play_idle()
		stage = "choice"
		btn_hesitate.visible = false
		btn_trust.text = "Nắm lấy tia sáng — Tin tưởng đi theo Phong"
		choice_panel.visible = true
	elif stage == "follow":
		_walk_away_with_phong()


func _summon_phong_sequence() -> void:
	stage = "phong_arrive"
	girl.control_enabled = false
	girl.action_locked = true
	hint_label.visible = false

	# Thu looks up toward the warm lantern light emerging from the center mist
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle_back")

	# Phong walks down the EXACT winding center dirt road, curving around the right side of the stone!
	phong.visible = true
	phong.position = Vector2(572, 162)
	phong.scale = Vector2(0.76, 0.76)
	phong.modulate.a = 0.0
	phong.set_facing_left(false)
	phong.play_walk()

	# Segment 1: upper misty trail -> curve right above stone
	var tw1 := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw1.tween_property(phong, "modulate:a", 1.0, 1.0)
	tw1.tween_property(phong, "position", Vector2(618, 250), 1.15)
	tw1.tween_property(phong, "scale", Vector2(0.88, 0.88), 1.15)
	await tw1.finished
	if not is_inside_tree():
		return

	# Segment 2: curve along the right dirt track cleanly beside the stone (NEVER through the stone!)
	phong.set_facing_left(false)
	var tw2 := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw2.tween_property(phong, "position", Vector2(674, 358), 1.15)
	tw2.tween_property(phong, "scale", Vector2.ONE, 1.15)
	tw2.tween_property(girl, "position", Vector2(516, 488), 0.9).set_delay(0.25)
	girl.animated_sprite.flip_h = true
	girl.animated_sprite.play("walk")
	await tw2.finished
	if not is_inside_tree():
		return
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle")

	# Segment 3: step onto the front-right dirt road facing Thu
	phong.set_facing_left(true)
	var tw3 := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw3.tween_property(phong, "position", Vector2(652, 476), 1.05)
	await tw3.finished
	if not is_inside_tree():
		return

	phong.play_idle()
	dialog.start(PHONG_MEET_DIALOG)


func _on_choose_hesitate() -> void:
	if stage != "choice":
		return
	asked_hesitate = true
	choice_panel.visible = false
	stage = "hesitate"
	dialog.start(HESITATE_DIALOG)


func _on_choose_trust() -> void:
	if stage != "choice":
		return
	choice_panel.visible = false
	stage = "follow"
	dialog.start(FOLLOW_DIALOG)


func _walk_away_with_phong() -> void:
	# Both Phong and Thu follow the EXACT dirt road curving around the right side of the stone into the center fog!
	var thu_col := girl.get_node_or_null("CollisionShape2D")
	if thu_col:
		thu_col.set_deferred("disabled", true)

	# Segment 1: step right-up around the stone marker
	phong.set_facing_left(false)
	phong.play_walk()
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("walk")

	var tw1 := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw1.tween_property(phong, "position", Vector2(674, 358), 1.1)
	tw1.tween_property(girl, "position", Vector2(650, 434), 1.15)
	await tw1.finished
	if not is_inside_tree():
		return

	# Segment 2: curve up-left around the upper edge of the stone onto the center trail
	phong.set_facing_left(true)
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("walk_up")

	var tw2 := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw2.tween_property(phong, "position", Vector2(616, 250), 1.15)
	tw2.tween_property(phong, "scale", Vector2(0.88, 0.88), 1.15)
	tw2.tween_property(girl, "position", Vector2(658, 336), 1.15)
	tw2.tween_property(girl, "scale", Vector2(0.76, 0.76), 1.15)
	await tw2.finished
	if not is_inside_tree():
		return

	# Segment 3: walk smoothly into the glowing misty center trail and fade out
	phong.set_facing_left(true)
	var tw3 := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw3.tween_property(phong, "position", Vector2(572, 162), 1.25)
	tw3.tween_property(phong, "scale", Vector2(0.72, 0.72), 1.25)
	tw3.tween_property(phong, "modulate:a", 0.0, 0.95).set_delay(0.30)
	tw3.tween_property(girl, "position", Vector2(592, 212), 1.35)
	tw3.tween_property(girl, "scale", Vector2(0.64, 0.64), 1.35)
	tw3.tween_property(girl, "modulate:a", 0.0, 0.95).set_delay(0.40)
	await tw3.finished
	if not is_inside_tree():
		return

	stage = "ending"
	ending_panel.visible = true
	var end_tw := create_tween()
	end_tw.tween_property(ending_panel, "modulate:a", 1.0, 1.6)


class _CrossroadsCanvas extends Node2D:
	var o: Node2D

	func _init(p_owner: Node2D) -> void:
		o = p_owner

	func _draw() -> void:
		if o.stage != "explore" or o.dialog.visible:
			return

		var pulse := 0.5 + 0.5 * sin(o._time * 3.8)
		for key in o._path_spots:
			var p: Vector2 = o._path_spots[key]["pos"]
			var is_hov: bool = (o.hovered_path == key)
			var is_done: bool = o.visited_paths.has(key)
			var col := Color(1.0, 0.94, 0.58, 0.95) if is_hov else (Color(0.55, 0.95, 0.75, 0.40 + pulse * 0.20) if is_done else Color(0.68, 0.86, 1.0, 0.42 + pulse * 0.34))
			var rad := (26.0 if is_hov else 21.0) + pulse * 5.0

			draw_set_transform(p + Vector2(0, 16), 0.0, Vector2(1.0, 0.48))
			draw_arc(Vector2.ZERO, rad, 0.0, TAU, 24, col, 2.2)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			# Directional glowing chevron on each of the 3 paths
			var dir := Vector2.UP
			if key == "left":
				dir = Vector2.LEFT
			elif key == "right":
				dir = Vector2.RIGHT
			var perp := Vector2(-dir.y, dir.x)
			var tip := p + dir * (16.0 + pulse * 6.0)
			draw_colored_polygon(PackedVector2Array([
				tip,
				tip - dir * 13.0 + perp * 9.0,
				tip - dir * 13.0 - perp * 9.0,
			]), col)

		# Center stone clue marker
		var sp: Vector2 = o._stone_pos + Vector2(0, 8)
		if o.visited_paths.size() >= 3:
			var sc := Color(1.0, 0.92, 0.55, 0.95) if o.hovered_stone else Color(1.0, 0.84, 0.42, 0.55 + pulse * 0.35)
			draw_set_transform(sp, 0.0, Vector2(1.0, 0.52))
			draw_arc(Vector2.ZERO, 58.0 + pulse * 8.0, 0.0, TAU, 30, sc, 2.8)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var tip: Vector2 = o._stone_pos + Vector2(0, -62.0 - pulse * 5.0)
			draw_colored_polygon(PackedVector2Array([
				tip,
				tip + Vector2(-8, -10),
				tip + Vector2(8, -10),
			]), sc)
		elif o.hovered_stone:
			draw_set_transform(sp, 0.0, Vector2(1.0, 0.52))
			draw_arc(Vector2.ZERO, 52.0, 0.0, TAU, 30, Color(0.68, 0.86, 1.0, 0.5), 2.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
