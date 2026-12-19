extends Node2D

@onready var girl = $Thu

var mid_thought_shown := false
var transitioning := false
var thought_label: Label
var thought_timer := 0.0


func _ready() -> void:
	girl.control_enabled = true
	$ExitToRiver.body_entered.connect(_on_exit_entered)
	_build_hud()
	_show_dad_echo_then_thought()


func _show_dad_echo_then_thought() -> void:
	thought_label.add_theme_color_override("font_color", Color(1.0, 0.46, 0.40, 0.96))
	_show_thought("Ba Thu (vọng từ trong nhà): \"Mày mà chạy ra khỏi nhà dám về tao đánh gãy chân!!\"", 3.4)
	await get_tree().create_timer(3.7).timeout
	if not is_inside_tree() or transitioning:
		return
	thought_label.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98, 0.95))
	_show_thought("Chân trần rát buốt trên con đường bùn lạnh... nhưng không thể quay lại...", 4.2)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 8
	add_child(hud)

	var hint := Label.new()
	hint.text = "Chạy tiếp dọc con đường mòn về phía phải ra bờ sông → (Giữ Shift để chạy nhanh)"
	hint.position = Vector2(24, 18)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(0.85, 0.90, 0.98, 0.85))
	hint.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.95))
	hint.add_theme_constant_override("outline_size", 4)
	hud.add_child(hint)

	thought_label = Label.new()
	thought_label.anchor_left = 0.0
	thought_label.anchor_right = 1.0
	thought_label.anchor_top = 1.0
	thought_label.anchor_bottom = 1.0
	thought_label.offset_left = 80
	thought_label.offset_right = -80
	thought_label.offset_top = -76
	thought_label.offset_bottom = -24
	thought_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	thought_label.add_theme_font_size_override("font_size", 18)
	thought_label.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98, 0.95))
	thought_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.05, 0.96))
	thought_label.add_theme_constant_override("outline_size", 5)
	hud.add_child(thought_label)


func _process(delta: float) -> void:
	if thought_timer > 0.0:
		thought_timer -= delta
		if thought_timer <= 0.0:
			var tw := create_tween()
			tw.tween_property(thought_label, "modulate:a", 0.0, 0.6)

	if not mid_thought_shown and girl.global_position.x > 520.0:
		mid_thought_shown = true
		_show_thought("Cây cối xung quanh tối đen rùng rợn... phía trước là bờ sông rồi...", 4.5)


func _show_thought(text: String, duration: float) -> void:
	thought_label.text = text
	thought_label.modulate.a = 1.0
	thought_timer = duration


func _on_exit_entered(body: Node) -> void:
	if body == girl and not transitioning:
		transitioning = true
		girl.control_enabled = false
		girl.animated_sprite.play("run")
		SceneTransition.change_scene("res://scenes/chapters/chapter_01/river.tscn", 0.75)
