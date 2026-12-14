
extends CharacterBody2D

signal defense_finished

const WALK_SPEED := 120.0
const RUN_SPEED := 210.0

const MOVE_BOUNDS := Rect2(9.0, 6.5, 1133.0, 636.5)

var control_enabled := false
var action_locked := false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	collision_mask = 0 
	animated_sprite.play("idle")


func _physics_process(delta: float) -> void:
	if not control_enabled or action_locked:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction == Vector2.ZERO:
		direction = Vector2(
			float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
		).normalized()

	if direction != Vector2.ZERO:
		if direction.x != 0.0:
			animated_sprite.flip_h = direction.x < 0.0
		var speed := RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
		velocity = direction * speed
		# Thu hiện có animation run, chưa có walk.
		play_animation("run")
	else:
		velocity = Vector2.ZERO
		play_animation("idle")

	move_and_slide()
	global_position = global_position.clamp(MOVE_BOUNDS.position, MOVE_BOUNDS.end)


func play_animation(animation_name: String) -> void:
	if animated_sprite.animation != animation_name:
		animated_sprite.play(animation_name)


func play_intro_defense() -> void:
	action_locked = true
	velocity.x = 0.0

	animated_sprite.play("defend")
	await animated_sprite.animation_finished

	if not is_inside_tree():
		return

	action_locked = false
	defense_finished.emit()
