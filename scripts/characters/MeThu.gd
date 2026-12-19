extends StaticBody2D

signal shield_triggered

var state := "cooking"
var shield_used := false
var thu_nearby := false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shield_zone: Area2D = $ShieldZone
@onready var body_collision: CollisionShape2D = $CollisionShape2D

var _speech_label: Label
var _speech_timer := 0.0
var _talking_from_dialog := false


func _ready() -> void:
	animated_sprite.play("cook")
	_sync_collision_with_visibility()
	shield_zone.body_entered.connect(_on_shield_zone_entered)
	shield_zone.body_exited.connect(_on_shield_zone_exited)

	_speech_label = Label.new()
	_speech_label.position = Vector2(-130, -96)
	_speech_label.custom_minimum_size = Vector2(260, 0)
	_speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.add_theme_font_size_override("font_size", 14)
	_speech_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82))
	_speech_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.06, 0.95))
	_speech_label.add_theme_constant_override("outline_size", 4)
	_speech_label.z_index = 25
	_speech_label.visible = false
	add_child(_speech_label)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_sync_collision_with_visibility()


func _sync_collision_with_visibility() -> void:
	collision_layer = 1 if visible else 0
	if body_collision:
		body_collision.set_deferred("disabled", not visible)


func _process(delta: float) -> void:
	if _speech_timer > 0.0:
		_speech_timer -= delta
		if _speech_timer <= 0.0:
			_speech_label.visible = false
			if state == "cooking" and not _talking_from_dialog:
				animated_sprite.flip_h = false
				animated_sprite.play("cook")


func start_talking(face_x: float = -1.0) -> void:
	if state != "cooking":
		return
	_talking_from_dialog = true
	if face_x >= 0.0:
		animated_sprite.flip_h = face_x < global_position.x
	animated_sprite.play("talk")


func listen_warmly(face_x: float = -1.0) -> void:
	if state != "cooking":
		return
	_talking_from_dialog = true
	if face_x >= 0.0:
		animated_sprite.flip_h = face_x < global_position.x
	animated_sprite.play("talk")
	animated_sprite.pause()
	animated_sprite.frame = 0


func stop_talking() -> void:
	_talking_from_dialog = false
	if state == "cooking" and _speech_timer <= 0.0:
		animated_sprite.flip_h = false
		animated_sprite.play("cook")


func say(text: String, duration := 3.0, face_x: float = -1.0) -> void:
	_speech_label.text = text
	_speech_label.visible = true
	_speech_timer = duration
	if state == "cooking":
		if face_x >= 0.0:
			animated_sprite.flip_h = face_x < global_position.x
		animated_sprite.play("talk")


func react_shocked(face_x: float) -> void:
	if state != "cooking":
		return
	state = "shock_cry"
	animated_sprite.flip_h = face_x < global_position.x
	animated_sprite.play("shock_cry")
	say("Ông ơi tôi lạy ông, tha cho con bé đi! Nó mới chút xíu à!\nThu ơi chạy ra cửa sau đi con!!", 4.0)


func can_shield_thu() -> bool:
	return (not shield_used) and thu_nearby and state != "shielding"


func perform_shield(attacker_x: float) -> void:
	if shield_used:
		return
	shield_used = true
	state = "shielding"
	animated_sprite.flip_h = attacker_x < global_position.x
	say("Đừng đánh nó nữa! Có đánh thì đánh tôi đây này!\nChạy mau đi Thu ơi, đừng quay lại!!", 3.6)
	shield_triggered.emit()

	animated_sprite.play("shield")
	await animated_sprite.animation_finished

	if not is_inside_tree():
		return

	state = "crouch_cry"
	animated_sprite.play("crouch_cry")


func _on_shield_zone_entered(body: Node) -> void:
	if body.name == "Thu":
		thu_nearby = true
		if not shield_used and state == "shock_cry":
			say("Lại đây mẹ che cho! Rồi chạy ra cửa sau mau!", 2.5)


func _on_shield_zone_exited(body: Node) -> void:
	if body.name == "Thu":
		thu_nearby = false
