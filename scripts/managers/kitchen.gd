extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")

const INTRO_COOK_DIALOG := [
	{"name": "Mẹ Thu", "text": "Thu ơi, nồi canh sắp sôi rồi. Con lại tủ chén bên trái lấy hộ mẹ hũ gia vị với!"},
	{"name": "Thu", "text": "Dạ mẹ, để con chạy đi lấy ngay ạ!"},
]

const GIVEN_SPICE_DIALOG := [
	{"name": "Mẹ Thu", "text": "Con gái mẹ ngoan quá. Giờ con lên gian nhà trước quét sơ nền nhà cho sạch, lát hai mẹ con ăn cơm nhé."},
	{"name": "Thu", "text": "Dạ mẹ, con lên quét nhà ngay đây!"},
]

@onready var girl: CharacterBody2D = $Thu
@onready var man = $BaThu
@onready var mother = $MeThu
@onready var door_escape: Area2D = $DoorEscape
@onready var atmosphere = $RoomAtmosphere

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
var spice_sprite: Sprite2D
var spice_pos := Vector2(252, 316)
var _pulse_time := 0.0


func _ready() -> void:
	is_chase_phase = (SceneTransition.story_phase == "chase")
	$DoorHouse.body_entered.connect(_on_door_house_entered)
	door_escape.body_entered.connect(_on_door_escape_entered)
	door_escape.body_exited.connect(_on_door_escape_exited)

	dialog = DialogBox.new()
	add_child(dialog)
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
		girl.position = Vector2(531, 520)
		girl.control_enabled = true
		hint_label.text = "Nhiệm vụ: Lên gian nhà trước (cửa phía dưới) để quét nhà giúp mẹ"
	else:
		spice_step = 0
		girl.position = Vector2(458, 392)
		girl.control_enabled = false
		girl.animated_sprite.flip_h = true
		girl.animated_sprite.play("idle")
		hint_label.text = "Nhiệm vụ: Phụ mẹ nấu ăn — Lấy hũ gia vị ở tủ chén bên trái"

		# Spawn visible spice jar by the cupboard
		spice_sprite = Sprite2D.new()
		spice_sprite.texture = load("res://assets/backgrounds/chapter_01/items/12_hu_nap_nho.png")
		spice_sprite.position = spice_pos
		spice_sprite.scale = Vector2(0.28, 0.28)
		spice_sprite.z_index = 2
		add_child(spice_sprite)

		await get_tree().create_timer(0.35).timeout
		if is_inside_tree():
			dialog.start(INTRO_COOK_DIALOG)

	guide_layer = _GuideMarkerCanvas.new(self)
	guide_layer.z_index = 15
	add_child(guide_layer)


func _setup_chase_phase() -> void:
	atmosphere.set_peaceful(false, 0.0)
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


func _on_dialog_finished() -> void:
	girl.control_enabled = true


func _process(delta: float) -> void:
	if is_chase_phase:
		return
	_pulse_time += delta
	if guide_layer:
		guide_layer.queue_redraw()

	if not girl.control_enabled or dialog.visible:
		interact_label.visible = false
		return

	if spice_step == 0 and girl.global_position.distance_to(spice_pos + Vector2(0, 20)) <= 92.0:
		interact_label.text = "[E / Space] Lấy hũ gia vị"
		interact_label.position = spice_pos + Vector2(-120, -48)
		interact_label.visible = true
	elif spice_step == 1 and girl.global_position.distance_to(mother.global_position + Vector2(0, 25)) <= 105.0:
		interact_label.text = "[E / Space] Đưa gia vị cho mẹ"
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
		if spice_step == 0 and girl.global_position.distance_to(spice_pos + Vector2(0, 20)) <= 92.0:
			get_viewport().set_input_as_handled()
			spice_step = 1
			if spice_sprite:
				spice_sprite.visible = false
			interact_label.visible = false
			hint_label.text = "Nhiệm vụ: Đem hũ gia vị lại cho mẹ bên bếp củi (Nhấn E / Space)"
			mother.say("Đem lại đây giúp mẹ nhé con!", 2.4)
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
		mother.say("Con lấy giúp mẹ hũ gia vị trước đã nhé!", 2.5)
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

	SceneTransition.change_scene("res://scenes/chapters/chapter_01/trail.tscn", 0.65)


class _GuideMarkerCanvas extends Node2D:
	var owner_k: Node2D

	func _init(p_owner: Node2D) -> void:
		owner_k = p_owner

	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(owner_k._pulse_time * 4.0)
		var pos := Vector2.ZERO
		if owner_k.spice_step == 0:
			pos = owner_k.spice_pos + Vector2(0, 12)
		elif owner_k.spice_step == 1:
			pos = owner_k.mother.global_position + Vector2(0, 56)
		elif owner_k.spice_step == 2:
			pos = Vector2(531, 592)
		else:
			return
		draw_set_transform(pos, 0.0, Vector2(1.0, 0.45))
		draw_arc(Vector2.ZERO, 20.0 + pulse * 8.0, 0.0, TAU, 24, Color(1.0, 0.90, 0.45, 0.50 + pulse * 0.35), 2.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
