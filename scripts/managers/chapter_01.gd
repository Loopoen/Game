extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")
const PuzzleOverlay := preload("res://scripts/puzzles/puzzle_overlay.gd")

const PAPER_DIALOG := [
	{"name": "Thu", "text": "“ĐỪNG NGHE LỜI NGỌT CỦA THỨ DƯỚI SÔNG”… Ai lại viết câu này rồi xé vụn giấu dưới nền nhà mình?!"},
	{"name": "Thu", "text": "Nét chữ run rẩy quá… Mình chưa kịp nghĩ nữa rồi — ngoài cửa có tiếng bước chân loạng choạng…"},
]

const DOOR_BANG_DIALOG := [
	{"name": "Ba Thu (ngoài cửa)", "text": "RẦM!! Đập cho tan cửa bây giờ! Con ranh kia chết đâu rồi hả?! Tao về tới ngõ mà mày dám đóng kín cửa nhốt tao ngoài mưa à?!"},
	{"name": "Thu", "text": "Thôi chết rồi… ba lại uống say mèm về nữa rồi… tay chân mình run quá…"},
]

const INTRO_DIALOG := [
	{"name": "Ba Thu", "text": "Con ranh mất dạy! Tao gọi khản cổ mà mày giả điếc đứng đó hả?! Nuôi mày tốn cơm tốn gạo mà mở cái cửa cũng không xong!"},
	{"name": "Thu", "text": "Á…!! Con xin ba… đau quá ba ơi… con đang quét nhà nên không nghe kịp… lần sau con chạy ra mở liền mà ba…"},
	{"name": "Ba Thu", "text": "Còn dám mở miệng cãi?! Lần sau cái đầu mày! Không đập cho mày một trận nhớ đời thì mày leo lên đầu tao ngồi luôn à?!"},
	{"name": "Thu", "text": "Ba ơi tha cho con… đau quá… mẹ ơi cứu con với…!!"},
]

var dialog: CanvasLayer
var puzzle_overlay: CanvasLayer
var intro_done := false
var dialog_stage := ""

var sweeping_phase := false
var sweeping_busy := false
var dust_spots: Array[Dictionary] = []
var swept_count := 0
var paper_phase := false
var paper_solved := false
var paper_spot := Vector2(545, 425)
var _pulse_time := 0.0
var _sweep_fx_time := 0.0
var _sweep_fx_pos := Vector2.ZERO

var hint_label: Label
var interact_label: Label
var bang_label: Label
var sweep_canvas: Node2D

@onready var girl: CharacterBody2D = $Thu
@onready var man = $BaThu
@onready var atmosphere = $RoomAtmosphere
@onready var cam: Camera2D = $Camera2D


func _ready() -> void:
	girl.control_enabled = false
	man.attack_started.connect(_on_man_attack_started)
	girl.defense_finished.connect(_on_girl_defense_finished)
	man.target_hit.connect(_on_man_target_hit)

	dialog = DialogBox.new()
	add_child(dialog)
	dialog.dialog_finished.connect(_on_dialog_finished)

	puzzle_overlay = PuzzleOverlay.new()
	add_child(puzzle_overlay)
	puzzle_overlay.solved.connect(_on_paper_puzzle_solved)
	puzzle_overlay.closed.connect(_on_paper_puzzle_closed)

	$DoorKitchen.body_entered.connect(_on_door_kitchen_entered)
	_build_ui()

	if SceneTransition.returning_from_kitchen:
		SceneTransition.returning_from_kitchen = false
		SceneTransition.story_phase = "chase"
		atmosphere.set_peaceful(false, 0.0)
		intro_done = true
		girl.position = Vector2(540, 320)
		girl.control_enabled = true
		hint_label.text = "Chạy trốn khỏi ba! Xuống bếp và mở cửa sau!"
		man.visible = false
		man.global_position = $DoorKitchen.global_position
		await get_tree().create_timer(0.5).timeout
		if not is_inside_tree():
			return
		man.visible = true
		man.target = girl
		man.start_chasing()
		return

	if SceneTransition.story_phase == "chase":
		atmosphere.set_peaceful(false, 0.0)
		man.start_intro(girl)
		return

	# Peaceful sweeping phase before father arrives drunk!
	_setup_sweeping_phase()


func _build_ui() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 8
	add_child(hud)

	hint_label = Label.new()
	hint_label.position = Vector2(24, 18)
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.80, 0.92))
	hint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.95))
	hint_label.add_theme_constant_override("outline_size", 4)
	hud.add_child(hint_label)

	interact_label = Label.new()
	interact_label.text = "[E / Space] Quét nhà"
	interact_label.custom_minimum_size = Vector2(200, 0)
	interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interact_label.add_theme_font_size_override("font_size", 15)
	interact_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.58))
	interact_label.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 0.96))
	interact_label.add_theme_constant_override("outline_size", 4)
	interact_label.z_index = 30
	interact_label.visible = false
	add_child(interact_label)

	bang_label = Label.new()
	bang_label.position = Vector2(410, 520)
	bang_label.custom_minimum_size = Vector2(260, 0)
	bang_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bang_label.add_theme_font_size_override("font_size", 28)
	bang_label.add_theme_color_override("font_color", Color(1.0, 0.32, 0.24))
	bang_label.add_theme_color_override("font_outline_color", Color(0.05, 0.01, 0.01, 0.98))
	bang_label.add_theme_constant_override("outline_size", 6)
	bang_label.z_index = 35
	bang_label.visible = false
	add_child(bang_label)


func _setup_sweeping_phase() -> void:
	sweeping_phase = true
	atmosphere.set_peaceful(true, 0.0)
	man.visible = false
	man.set_physics_process(false)

	girl.position = Vector2(540, 315)
	girl.control_enabled = true

	dust_spots = [
		{"pos": Vector2(355, 445), "swept": false},
		{"pos": Vector2(545, 425), "swept": false},
		{"pos": Vector2(665, 365), "swept": false},
	]
	swept_count = 0
	hint_label.text = "Nhiệm vụ: Quét sạch nền nhà trước (0/3) — Đến gần đống bụi và nhấn E / Space"

	sweep_canvas = _SweepCanvas.new(self)
	sweep_canvas.z_index = 12
	add_child(sweep_canvas)


func _process(delta: float) -> void:
	_pulse_time += delta
	if _sweep_fx_time > 0.0:
		_sweep_fx_time = maxf(_sweep_fx_time - delta, 0.0)

	if sweep_canvas:
		sweep_canvas.queue_redraw()

	interact_label.visible = false
	if dialog.visible or (puzzle_overlay and puzzle_overlay.is_open()) or not girl.control_enabled:
		return

	if sweeping_phase:
		if sweeping_busy:
			return
		var nearest := _find_nearest_dust()
		if nearest >= 0:
			var p: Vector2 = dust_spots[nearest]["pos"]
			interact_label.text = "[E / Space] Quét nhà"
			interact_label.position = p + Vector2(-100, -54)
			interact_label.visible = true
	elif paper_phase and not paper_solved:
		if _is_near_paper():
			interact_label.text = "[E / Space] Nhặt mảnh giấy"
			interact_label.position = paper_spot + Vector2(-100, -48)
			interact_label.visible = true


func _is_near_paper() -> bool:
	var feet_pos := girl.global_position + Vector2(0, 40)
	return feet_pos.distance_to(paper_spot) <= 90.0


func _find_nearest_dust() -> int:
	var best := -1
	var best_d := 88.0
	var feet_pos := girl.global_position + Vector2(0, 40)
	for i in range(dust_spots.size()):
		if dust_spots[i]["swept"]:
			continue
		var d := feet_pos.distance_to(dust_spots[i]["pos"])
		if d < best_d:
			best_d = d
			best = i
	return best


func _unhandled_input(event: InputEvent) -> void:
	if dialog.visible or (puzzle_overlay and puzzle_overlay.is_open()) or not girl.control_enabled:
		return

	var pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E or event.physical_keycode == KEY_SPACE or event.physical_keycode == KEY_ENTER:
			pressed = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select"):
		pressed = true

	if not pressed:
		return

	if paper_phase and not paper_solved:
		if _is_near_paper():
			get_viewport().set_input_as_handled()
			_open_paper_puzzle()
		return

	if not sweeping_phase or sweeping_busy:
		return

	var idx := _find_nearest_dust()
	if idx >= 0:
		get_viewport().set_input_as_handled()
		_perform_sweep(idx)


func _perform_sweep(idx: int) -> void:
	sweeping_busy = true
	girl.control_enabled = false
	interact_label.visible = false

	var spot_pos: Vector2 = dust_spots[idx]["pos"]
	girl.animated_sprite.flip_h = spot_pos.x < girl.global_position.x
	girl.animated_sprite.play("walk")
	_sweep_fx_pos = spot_pos
	_sweep_fx_time = 0.55

	await get_tree().create_timer(0.55).timeout
	if not is_inside_tree():
		return

	dust_spots[idx]["swept"] = true
	swept_count += 1
	girl.animated_sprite.play("idle")
	sweeping_busy = false

	if swept_count < dust_spots.size():
		hint_label.text = "Nhiệm vụ: Quét sạch nền nhà trước (%d/%d) — Đến gần đống bụi và nhấn E / Space" % [swept_count, dust_spots.size()]
		girl.control_enabled = true
	else:
		_begin_paper_phase(spot_pos)


func _begin_paper_phase(spot_pos: Vector2) -> void:
	sweeping_phase = false
	paper_phase = true
	paper_solved = false
	paper_spot = spot_pos
	girl.control_enabled = true
	girl.animated_sprite.play("idle")
	hint_label.text = "Có gì đó trắng lộ ra dưới lớp bụi… Lại gần mảnh giấy và nhấn E / Space để nhặt"


func _open_paper_puzzle() -> void:
	if not puzzle_overlay or puzzle_overlay.is_open():
		return
	girl.control_enabled = false
	girl.velocity = Vector2.ZERO
	girl.animated_sprite.play("idle")
	interact_label.visible = false
	puzzle_overlay.open({
		"kind": "order",
		"theme": "paper",
		"badge_text": "MẢNH GIẤY RÁCH DƯỚI NỀN",
		"tile_style": "word",
		"title": "Chữ viết dưới nền nhà",
		"subtitle": "Tám mảnh chữ lạnh buốt, nét bút run như có ai vừa viết vừa ngoái nhìn ra cửa… Hai mảnh lạc từ một dòng khác rách lẫn vào.",
		"clue": "“Mực chưa kịp khô… mùi tanh lạnh bốc lên từ mặt giấy.”\nHai mảnh chữ không thuộc về câu này. Ghép 8 mảnh còn lại thành một lời hoàn chỉnh — trước khi bóng đen ngoài cửa kịp tới.",
		"slots_caption": "Ghép lại lời cảnh báo",
		"tray_caption": "Chọn mảnh chữ rồi bấm vào ô để đặt — chuột phải để trả lại khay",
		"empty_label": "___",
		"slot_size": Vector2(96, 62),
		"slot_gap": 8,
		"items": [
			{"label": "ĐỪNG"},
			{"label": "NGHE"},
			{"label": "LỜI"},
			{"label": "NGỌT"},
			{"label": "CỦA"},
			{"label": "THỨ"},
			{"label": "DƯỚI"},
			{"label": "SÔNG"},
			{"label": "HÃY"},
			{"label": "BÊN"},
		],
		"solution": [0, 1, 2, 3, 4, 5, 6, 7],
		"primary_text": "Ghép câu",
		"hints": [
			"Lời mở đầu là một tiếng gào nghẹn trong cổ họng: “ĐỪNG…”",
			"Sau “lời” là vị ngọt giả tạo đến rợn người: “NGỌT”.",
			"“Thứ” ấy trồi lên từ bùn đen — hai chữ DƯỚI, SÔNG khép lại câu.",
			"Hai mảnh thừa (“HÃY”, “BÊN”) như bị ai cố tình nhét vào để đánh lạc hướng.",
		],
		"incomplete_text": "Còn ô trống… Lời cảnh báo chưa trọn thì thứ dưới sông vẫn còn nghe được tiếng em.",
		"wrong_text": "Câu vừa ghép nghe như có ai đọc ngược lại sau gáy… Hai mảnh thừa vẫn nằm trong khay, đọc lại cho đúng nhịp.",
		"success_text": "“ĐỪNG NGHE LỜI NGỌT CỦA THỨ DƯỚI SÔNG” — nét chữ cuối run lên, mực đen ngấm lan như có ai vừa áp bàn tay lạnh lên mặt giấy…",
	})


func _on_paper_puzzle_solved() -> void:
	if not paper_phase or paper_solved:
		return
	paper_phase = false
	paper_solved = true
	hint_label.text = ""
	interact_label.visible = false
	girl.control_enabled = false
	girl.animated_sprite.play("idle")
	dialog_stage = "paper"
	dialog.start(PAPER_DIALOG)


func _on_paper_puzzle_closed() -> void:
	if paper_phase and not paper_solved and not dialog.visible:
		girl.control_enabled = true
		hint_label.text = "Có gì đó trắng lộ ra dưới lớp bụi… Lại gần mảnh giấy và nhấn E / Space để nhặt"


func _shake_camera(intensity: float, duration: float) -> void:
	var orig := Vector2(576, 324)
	var steps := int(duration / 0.04)
	for i in range(steps):
		cam.position = orig + Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		await get_tree().create_timer(0.04).timeout
		if not is_inside_tree():
			return
	cam.position = orig


func _trigger_drunk_dad_arrival() -> void:
	girl.control_enabled = false
	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("scared")

	# 3 heavy bangs at the front door!
	for bang_text in ["RẦM!", "RẦM!!", "RẦM!!!"]:
		bang_label.text = bang_text
		bang_label.visible = true
		await _shake_camera(9.0 if bang_text == "RẦM!!!" else 6.0, 0.24)
		if not is_inside_tree():
			return
		bang_label.visible = false
		await get_tree().create_timer(0.28).timeout
		if not is_inside_tree():
			return

	# Plunge room from warm peaceful evening into dark gloomy storm dread!
	atmosphere.set_peaceful(false, 1.5)
	dialog_stage = "door_bang"
	dialog.start(DOOR_BANG_DIALOG)


func _on_man_attack_started() -> void:
	girl.play_intro_defense()


func _on_girl_defense_finished() -> void:
	if dialog.visible:
		return
	if not intro_done:
		man.start_shouting()
		dialog_stage = "dad_threat"
		dialog.start(INTRO_DIALOG)
	else:
		girl.control_enabled = true


func _on_dialog_finished() -> void:
	if dialog_stage == "paper":
		dialog_stage = ""
		_trigger_drunk_dad_arrival()
		return

	if dialog_stage == "door_bang":
		dialog_stage = ""
		# Drunk father kicks in from the front door and marches straight at Thu!
		man.global_position = Vector2(540, 578)
		man.visible = true
		man.set_physics_process(true)
		man.start_intro(girl)
		return

	dialog_stage = ""
	intro_done = true
	SceneTransition.story_phase = "chase"
	girl.control_enabled = true
	hint_label.text = "Chạy xuống bếp (cửa phía trên) rồi mở cửa sau trốn thoát!"
	man.start_chasing()


func _on_man_target_hit() -> void:
	girl.play_intro_defense()


func _on_door_kitchen_entered(body: Node) -> void:
	if body != girl:
		return
	if intro_done:
		girl.control_enabled = false
		SceneTransition.change_scene("res://scenes/chapters/chapter_01/kitten.tscn")
	elif sweeping_phase:
		hint_label.text = "Quét xong nền nhà trước (%d/%d) rồi hãy xuống bếp nhé!" % [swept_count, dust_spots.size()]
	elif paper_phase:
		hint_label.text = "Nhặt và ghép mảnh giấy dưới nền trước đã…"


class _SweepCanvas extends Node2D:
	var owner_h: Node2D

	func _init(p_owner: Node2D) -> void:
		owner_h = p_owner

	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(owner_h._pulse_time * 4.0)
		for sp in owner_h.dust_spots:
			if sp["swept"]:
				continue
			var p: Vector2 = sp["pos"]
			# Earthy dust & dry leaf clutter patch
			draw_set_transform(p, 0.0, Vector2(1.0, 0.48))
			draw_circle(Vector2.ZERO, 22.0, Color(0.45, 0.36, 0.25, 0.55))
			draw_circle(Vector2(-10, -4), 10.0, Color(0.32, 0.26, 0.18, 0.72))
			draw_circle(Vector2(11, 5), 9.0, Color(0.52, 0.42, 0.28, 0.68))
			draw_circle(Vector2(2, -7), 6.0, Color(0.28, 0.24, 0.17, 0.78))
			draw_arc(Vector2.ZERO, 24.0 + pulse * 6.0, 0.0, TAU, 24, Color(1.0, 0.90, 0.45, 0.45 + pulse * 0.35), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Torn paper revealed under the dust after sweeping
		if owner_h.paper_phase and not owner_h.paper_solved:
			var pp: Vector2 = owner_h.paper_spot
			draw_set_transform(pp, 0.0, Vector2(1.0, 0.5))
			draw_arc(Vector2.ZERO, 30.0 + pulse * 7.0, 0.0, TAU, 26, Color(1.0, 0.92, 0.55, 0.50 + pulse * 0.35), 2.2)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(pp, -0.16, Vector2.ONE)
			draw_colored_polygon(PackedVector2Array([
				Vector2(-22, -14), Vector2(20, -17), Vector2(24, -2),
				Vector2(17, 4), Vector2(22, 13), Vector2(-8, 16),
				Vector2(-14, 9), Vector2(-24, 11), Vector2(-19, 0),
			]), Color(0.93, 0.89, 0.78, 0.97))
			for k in range(4):
				draw_line(Vector2(-14, -9 + k * 5.5), Vector2(14 - (k % 2) * 5, -10 + k * 5.5), Color(0.25, 0.20, 0.18, 0.75), 1.7)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Sweeping broom & dust puff visual when Thu sweeps
		if owner_h._sweep_fx_time > 0.0:
			var t: float = owner_h._sweep_fx_time / 0.55
			var swing := sin(t * TAU * 2.5) * 18.0
			var base: Vector2 = owner_h._sweep_fx_pos
			var handle_top := base + Vector2(-12.0 - swing * 0.4, -52.0)
			var brush_tip := base + Vector2(swing, 4.0)
			draw_line(handle_top, brush_tip, Color(0.58, 0.42, 0.22, 0.95), 4.0)
			draw_line(brush_tip + Vector2(-9, 2), brush_tip + Vector2(9, 2), Color(0.76, 0.62, 0.34, 0.95), 6.0)
			for i in range(4):
				var puff := base + Vector2(swing * 0.7 + (i - 1.5) * 10.0, -(1.0 - t) * 20.0 - i * 2.0)
				draw_circle(puff, 5.0 + (1.0 - t) * 5.0, Color(0.78, 0.72, 0.60, t * 0.55))
