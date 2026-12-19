extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")

const INTRO_COOK_DIALOG := [
	{"name": "Mẹ Thu", "text": "Thu ơi, nồi canh sắp sôi rồi. Con chạy qua tủ chén lấy giùm mẹ hũ đường nhanh đi, lát ba mày về chưa có cơm ổng lại kiếm chuyện…"},
	{"name": "Thu", "text": "Dạ mẹ, để con chạy lấy liền ạ!"},
]

const GIVEN_SPICE_DIALOG := [
	{"name": "Mẹ Thu", "text": "Ừ, ngoan lắm. Con lên nhà trước quét sơ cái nền giùm mẹ đi, lỡ ba mày say về thấy nhà dơ ổng lại nổi khùng lên…"},
	{"name": "Thu", "text": "Dạ… con lên quét liền, mẹ đừng lo nha mẹ."},
]

@onready var girl: CharacterBody2D = $Thu
@onready var man = $BaThu
@onready var mother = $MeThu
@onready var door_escape: Area2D = $DoorEscape
@onready var atmosphere = $RoomAtmosphere
@onready var spice_jar: Node2D = $Props/TuChenGo/SpiceJar

var dialog: CanvasLayer
var near_escape_door := false
var escaping := false
var prompt_label: Label
var hint_label: Label
var interact_label: Label
var guide_layer: Node2D

# Peaceful cooking task state
var is_chase_phase := false
var spice_step := 0 # 0: fetch spice, 1: bring to Mom, 2: done -> go up to living room
var spice_interact_pos := Vector2(216, 312)
var spice_stand_pos := Vector2(216, 352)
var _pulse_time := 0.0


func _ready() -> void:
	is_chase_phase = (SceneTransition.story_phase == "chase")
	$DoorHouse.body_entered.connect(_on_door_house_entered)
	door_escape.body_entered.connect(_on_door_escape_entered)
	door_escape.body_exited.connect(_on_door_escape_exited)

	dialog = DialogBox.new()
	add_child(dialog)
	dialog.line_changed.connect(_on_dialog_line_changed)
	dialog.dialog_finished.connect(_on_dialog_finished)

	_build_ui_prompts()

	if is_chase_phase:
		_setup_chase_phase()
	else:
		_setup_peaceful_cooking_phase()


func _setup_peaceful_cooking_phase() -> void:
	atmosphere.set_peaceful(true, 0.0)
	man.visible = false
	man.set_physics_process(false)

	if SceneTransition.story_phase == "house_sweep":
		# Player returned to kitchen after already finishing spice task
		spice_step = 2
		if spice_jar:
			spice_jar.visible = false
		girl.position = Vector2(531, 520)
		girl.control_enabled = true
		hint_label.text = "Nhiệm vụ: Lên gian nhà trước (cửa phía dưới) để quét nhà giúp mẹ"
	else:
		spice_step = 0
		if spice_jar:
			spice_jar.visible = true
		girl.position = Vector2(526, 408)
		girl.control_enabled = false
		girl.animated_sprite.flip_h = true
		girl.animated_sprite.play("idle")
		hint_label.text = "Nhiệm vụ: Phụ mẹ nấu ăn — Lấy hũ đường trên tủ chén bên trái"

		await get_tree().create_timer(0.35).timeout
		if is_inside_tree():
			dialog.start(INTRO_COOK_DIALOG)

	guide_layer = _GuideMarkerCanvas.new(self)
	guide_layer.z_index = 15
	add_child(guide_layer)


func _setup_chase_phase() -> void:
	atmosphere.set_peaceful(false, 0.0)
	if spice_jar:
		spice_jar.visible = false
	girl.position = Vector2(531, 520)
	girl.control_enabled = true
	man.target_hit.connect(_on_man_target_hit)
	girl.defense_finished.connect(_on_girl_defense_finished)
	hint_label.text = "Chạy tới cửa sau bên phải bếp để mở cửa trốn thoát! (Nhấn E / Space)"

	man.visible = false
	man.global_position = $DoorHouse.global_position
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree() or escaping:
		return
	man.visible = true
	man.target = girl
	man.start_chasing()
	mother.react_shocked(man.global_position.x)


func _build_ui_prompts() -> void:
	prompt_label = Label.new()
	prompt_label.text = "[E / Space] Mở cửa chạy trốn"
	prompt_label.position = Vector2(760, 318)
	prompt_label.custom_minimum_size = Vector2(220, 0)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 15)
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	prompt_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.06, 0.96))
	prompt_label.add_theme_constant_override("outline_size", 4)
	prompt_label.z_index = 30
	prompt_label.visible = false
	add_child(prompt_label)

	interact_label = Label.new()
	interact_label.custom_minimum_size = Vector2(240, 0)
	interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interact_label.add_theme_font_size_override("font_size", 15)
	interact_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.58))
	interact_label.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 0.95))
	interact_label.add_theme_constant_override("outline_size", 4)
	interact_label.z_index = 30
	interact_label.visible = false
	add_child(interact_label)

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


func _on_dialog_line_changed(speaker: String) -> void:
	if is_chase_phase:
		return
	if speaker == "Mẹ Thu":
		mother.start_talking(girl.global_position.x)
		girl.animated_sprite.play("idle")
	elif speaker == "Thu":
		mother.listen_warmly(girl.global_position.x)
		girl.animated_sprite.play("happy")


func _on_dialog_finished() -> void:
	mother.stop_talking()
	girl.animated_sprite.play("idle")
	girl.control_enabled = true


func _get_spice_world_pos() -> Vector2:
	if spice_jar:
		return spice_jar.global_position
	return Vector2(233, 273)


func _pickup_spice_jar() -> void:
	spice_step = 1
	interact_label.visible = false
	hint_label.text = "Nhiệm vụ: Đem hũ đường lại cho mẹ bên bếp củi (Nhấn E / Space)"
	mother.say("Đem nhanh lại đây cho mẹ đi con!", 2.4, girl.global_position.x)
	if spice_jar:
		var tw := create_tween()
		tw.tween_property(spice_jar, "position:y", spice_jar.position.y - 12.0, 0.18)
		tw.parallel().tween_property(spice_jar, "modulate:a", 0.0, 0.18)
		tw.finished.connect(func() -> void:
			if is_instance_valid(spice_jar):
				spice_jar.visible = false
		)


func _process(delta: float) -> void:
	if is_chase_phase:
		return
	_pulse_time += delta
	if guide_layer:
		guide_layer.queue_redraw()

	if not girl.control_enabled or dialog.visible:
		interact_label.visible = false
		return

	if spice_step == 0 and girl.global_position.distance_to(spice_interact_pos) <= 82.0:
		interact_label.text = "[E / Space] Lấy hũ đường"
		interact_label.position = _get_spice_world_pos() + Vector2(-120, -52)
		interact_label.visible = true
	elif spice_step == 1 and girl.global_position.distance_to(mother.global_position + Vector2(0, 25)) <= 105.0:
		interact_label.text = "[E / Space] Đưa hũ đường cho mẹ"
		interact_label.position = mother.global_position + Vector2(-120, -78)
		interact_label.visible = true
	else:
		interact_label.visible = false


func _physics_process(_delta: float) -> void:
	if not is_chase_phase or escaping:
		return
	if man.visible and not bool(man.get("staggered")) and mother.can_shield_thu():
		if man.global_position.distance_to(girl.global_position) <= 88.0:
			_trigger_mother_shield()


func _unhandled_input(event: InputEvent) -> void:
	if dialog.visible:
		return

	var pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E or event.physical_keycode == KEY_SPACE or event.physical_keycode == KEY_ENTER:
			pressed = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select"):
		pressed = true

	if not pressed or not girl.control_enabled:
		return

	if not is_chase_phase:
		if spice_step == 0 and girl.global_position.distance_to(spice_interact_pos) <= 82.0:
			get_viewport().set_input_as_handled()
			_pickup_spice_jar()
		elif spice_step == 1 and girl.global_position.distance_to(mother.global_position + Vector2(0, 25)) <= 105.0:
			get_viewport().set_input_as_handled()
			spice_step = 2
			interact_label.visible = false
			girl.control_enabled = false
			SceneTransition.story_phase = "house_sweep"
			hint_label.text = "Nhiệm vụ: Đi xuống cửa phía dưới để lên phòng khách quét nhà"
			dialog.start(GIVEN_SPICE_DIALOG)
		return

	if not escaping and near_escape_door:
		get_viewport().set_input_as_handled()
		_open_kitchen_door_and_escape()


func _on_man_target_hit() -> void:
	if escaping:
		return
	if mother.can_shield_thu():
		_trigger_mother_shield()
		return
	girl.play_intro_defense()


func _trigger_mother_shield() -> void:
	mother.perform_shield(man.global_position.x)
	if man.has_method("stagger_from_shield"):
		man.stagger_from_shield(mother.global_position, 1.8)
	else:
		man.cooldown = 2.2
		man.chasing = false
		await get_tree().create_timer(1.8).timeout
		if is_inside_tree() and not escaping:
			man.start_chasing()


func _on_girl_defense_finished() -> void:
	if not escaping:
		girl.control_enabled = true


func _on_door_house_entered(body: Node) -> void:
	if body != girl or escaping:
		return
	if not is_chase_phase and spice_step < 2:
		mother.say("Lấy giùm mẹ hũ đường trước đã con ơi!", 2.5, girl.global_position.x)
		return
	girl.control_enabled = false
	SceneTransition.returning_from_kitchen = is_chase_phase
	SceneTransition.change_scene("res://scenes/chapters/chapter_01/house.tscn")


func _on_door_escape_entered(body: Node) -> void:
	if body == girl and is_chase_phase and not escaping:
		near_escape_door = true
		prompt_label.visible = true


func _on_door_escape_exited(body: Node) -> void:
	if body == girl:
		near_escape_door = false
		prompt_label.visible = false


func _open_kitchen_door_and_escape() -> void:
	escaping = true
	girl.control_enabled = false
	girl.action_locked = true
	if man.has_method("pause_chase"):
		man.pause_chase()
	else:
		man.chasing = false
		man.approaching = false
	prompt_label.text = "Cạch...! Đang mở chốt cửa..."
	prompt_label.visible = true
	hint_label.visible = false

	var door_gap := Polygon2D.new()
	door_gap.polygon = PackedVector2Array([
		Vector2(928, 314),
		Vector2(962, 336),
		Vector2(960, 444),
		Vector2(926, 420),
	])
	door_gap.color = Color(0.06, 0.09, 0.14, 0.92)
	door_gap.z_index = 2
	add_child(door_gap)

	girl.animated_sprite.flip_h = false
	girl.animated_sprite.play("idle")
	await get_tree().create_timer(0.32).timeout
	if not is_inside_tree():
		return

	prompt_label.visible = false
	girl.animated_sprite.play("run")
	var tw := create_tween()
	tw.tween_property(girl, "global_position", Vector2(972, 396), 0.50)
	tw.parallel().tween_property(girl, "modulate:a", 0.0, 0.45).set_delay(0.12)
	await tw.finished
	if not is_inside_tree():
		return

	# Ba Thu rages & shouts loudly after Thu flees out the back door!
	if man.visible:
		man.animated_sprite.flip_h = false
		if man.has_method("start_shouting"):
			man.start_shouting()
		else:
			man.animated_sprite.play("shout")

	var shout_layer := CanvasLayer.new()
	shout_layer.layer = 14
	add_child(shout_layer)

	var shout_label := Label.new()
	shout_label.text = "Ba Thu: \"MÀY MÀ CHẠY RA KHỎI NHÀ DÁM VỀ TAO ĐÁNH GÃY CHÂN!!\""
	shout_label.anchor_left = 0.0
	shout_label.anchor_right = 1.0
	shout_label.anchor_top = 0.5
	shout_label.anchor_bottom = 0.5
	shout_label.offset_left = 60
	shout_label.offset_right = -60
	shout_label.offset_top = -150
	shout_label.offset_bottom = -80
	shout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shout_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shout_label.add_theme_font_size_override("font_size", 24)
	shout_label.add_theme_color_override("font_color", Color(1.0, 0.34, 0.28))
	shout_label.add_theme_color_override("font_outline_color", Color(0.05, 0.01, 0.01, 0.98))
	shout_label.add_theme_constant_override("outline_size", 6)
	shout_layer.add_child(shout_label)

	var orig_pos := position
	for _i in range(10):
		if not is_inside_tree():
			return
		position = orig_pos + Vector2(randf_range(-5.5, 5.5), randf_range(-4.0, 4.0))
		await get_tree().create_timer(0.045).timeout
	position = orig_pos

	await get_tree().create_timer(1.45).timeout
	if not is_inside_tree():
		return

	SceneTransition.change_scene("res://scenes/chapters/chapter_01/trail.tscn", 0.65)


class _GuideMarkerCanvas extends Node2D:
	var owner_k: Node2D

	func _init(p_owner: Node2D) -> void:
		owner_k = p_owner

	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(owner_k._pulse_time * 4.0)
		var pos := Vector2.ZERO
		if owner_k.spice_step == 0:
			# Standing guide ring right in front of the cupboard
			pos = owner_k.spice_stand_pos
			var jar_pos: Vector2 = owner_k._get_spice_world_pos()
			# Soft warm highlight around the spice jar on the cupboard counter
			draw_arc(jar_pos, 11.0 + pulse * 3.0, 0.0, TAU, 24, Color(1.0, 0.92, 0.50, 0.55 + pulse * 0.35), 1.8)
			# Small bobbing pointer chevron above the spice jar
			var tip := jar_pos + Vector2(0.0, -17.0 - pulse * 4.0)
			draw_colored_polygon(PackedVector2Array([
				tip,
				tip + Vector2(-5.0, -6.0),
				tip + Vector2(5.0, -6.0),
			]), Color(1.0, 0.92, 0.52, 0.78 + pulse * 0.22))
		elif owner_k.spice_step == 1:
			pos = owner_k.mother.global_position + Vector2(0, 56)
		elif owner_k.spice_step == 2:
			pos = Vector2(531, 592)
		else:
			return
		draw_set_transform(pos, 0.0, Vector2(1.0, 0.45))
		draw_arc(Vector2.ZERO, 20.0 + pulse * 8.0, 0.0, TAU, 24, Color(1.0, 0.90, 0.45, 0.50 + pulse * 0.35), 2.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
