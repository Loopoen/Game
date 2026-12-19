extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var lantern_light: PointLight2D = $LanternLight
@onready var body_collision: CollisionShape2D = $CollisionShape2D

var _time := 0.0
var _lantern_base_pos := Vector2(-18.0, 20.0)


func _ready() -> void:
	collision_mask = 0
	animated_sprite.play("idle")
	_sync_collision_with_visibility()
	_setup_lantern_light()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_sync_collision_with_visibility()


func _sync_collision_with_visibility() -> void:
	collision_layer = 1 if visible else 0
	if body_collision:
		body_collision.set_deferred("disabled", not visible)


func _setup_lantern_light() -> void:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 0.92, 0.70, 0.55),
		Color(1.0, 0.76, 0.36, 0.16),
		Color(1.0, 0.68, 0.25, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)

	lantern_light.texture = tex
	lantern_light.color = Color(1.0, 0.78, 0.38)
	lantern_light.energy = 1.65
	lantern_light.texture_scale = 2.65
	lantern_light.blend_mode = Light2D.BLEND_MODE_ADD
	_update_lantern_pos()


func set_facing_left(left: bool) -> void:
	animated_sprite.flip_h = left
	_update_lantern_pos()


func play_idle() -> void:
	animated_sprite.play("idle")


func play_walk() -> void:
	animated_sprite.play("walk")


func play_run() -> void:
	animated_sprite.play("run")


func play_talk() -> void:
	animated_sprite.play("talk")


func listen_calmly() -> void:
	animated_sprite.play("talk")
	animated_sprite.pause()
	animated_sprite.frame = 0


func _update_lantern_pos() -> void:
	var lx := -_lantern_base_pos.x if animated_sprite.flip_h else _lantern_base_pos.x
	var ly := _lantern_base_pos.y
	# When Phong raises the lantern during talk frames 1 & 2, lift the light smoothly with it!
	if animated_sprite.animation == "talk" and (animated_sprite.frame == 1 or animated_sprite.frame == 2):
		ly -= 16.0
		lx *= 0.55
	lantern_light.position = Vector2(lx, ly)


func _process(delta: float) -> void:
	_time += delta
	var flicker := sin(_time * 6.8) * 0.12 + sin(_time * 13.4) * 0.05
	lantern_light.energy = 1.65 + flicker
	_update_lantern_pos()
