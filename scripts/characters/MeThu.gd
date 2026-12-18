extends StaticBody2D

signal shield_triggered

var state := "cooking"
var shield_used := false
var thu_nearby := false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shield_zone: Area2D = $ShieldZone

var _speech_label: Label
var _speech_timer := 0.0


func _ready() -> void:
	animated_sprite.play("cook")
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


func _process(delta: float) -> void:
	if _speech_timer > 0.0:
		_speech_timer -= delta
		if _speech_timer <= 0.0:
			_speech_label.visible = false


func say(text: String, duration := 3.0) -> void:
	_speech_label.text = text
	_speech_label.visible = true
	_speech_timer = duration


func react_shocked(face_x: float) -> void:
	if state != "cooking":
		return
	state = "shock_cry"
	animated_sprite.flip_h = face_x < global_position.x
	animated_sprite.play("shock_cry")
	say("Ông ơi xin ông đừng đánh con bé nữa!\nThu ơi chạy ra cửa sau đi con!", 4.0)


func can_shield_thu() -> bool:
	return (not shield_used) and thu_nearby and state != "shielding"


func perform_shield(attacker_x: float) -> void:
	if shield_used:
		return
	shield_used = true
	state = "shielding"
	animated_sprite.flip_h = attacker_x < global_position.x
	say("Đừng đánh con! Đánh tôi đây này!\nChạy mau đi Thu ơi!", 3.6)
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
