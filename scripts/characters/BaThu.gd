
extends CharacterBody2D

signal attack_started
signal target_hit

const CHASE_SPEED := 85.0
const APPROACH_SPEED := 150.0
const STOP_DISTANCE := 65.0
const ATTACK_COOLDOWN := 1.0
const MOVE_BOUNDS := Rect2(9.0, 6.5, 1133.0, 636.5)

var target: CharacterBody2D
var approaching := false
var chasing := false
var attacking := false
var cooldown := 0.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	collision_mask = 0
	animated_sprite.play("idle")


func _physics_process(delta: float) -> void:
	cooldown = maxf(cooldown - delta, 0.0)

	if attacking or target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var offset := target.global_position - global_position
	var distance := offset.length()

	if (approaching or chasing) and distance > STOP_DISTANCE:
		velocity = offset / distance * (APPROACH_SPEED if approaching else CHASE_SPEED)
		if absf(offset.x) > 1.0:
			animated_sprite.flip_h = offset.x < 0.0
		animated_sprite.play("walk")
	else:
		velocity = Vector2.ZERO
		if approaching:
			start_attack()
		elif chasing and cooldown <= 0.0:
			start_attack()
		else:
			animated_sprite.play("idle")

	move_and_slide()
	global_position = global_position.clamp(MOVE_BOUNDS.position, MOVE_BOUNDS.end)


func start_intro(player: CharacterBody2D) -> void:
	target = player
	approaching = true
	chasing = false


func start_attack() -> void:
	if attacking:
		return

	attacking = true
	if approaching:
		attack_started.emit() 
	else:
		target_hit.emit() 

	animated_sprite.play("attack")
	await animated_sprite.animation_finished

	if not is_inside_tree():
		return

	attacking = false
	approaching = false
	cooldown = ATTACK_COOLDOWN


func start_chasing() -> void:
	approaching = false
	chasing = true
