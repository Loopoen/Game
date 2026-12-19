extends CanvasLayer

signal dialog_finished
signal line_changed(speaker: String)

var lines: Array = []
var index := 0
var typing := false

var panel: PanelContainer
var normal_style: StyleBoxFlat
var horror_style: StyleBoxFlat
var horror_font: FontVariation
var name_label: Label
var text_label: RichTextLabel
var hint_label: Label
var tween: Tween


func _ready() -> void:
	layer = 10
	visible = false

	var base_horror: FontFile = load("res://assets/fonts/horror_whisper.ttf")
	if base_horror:
		horror_font = FontVariation.new()
		horror_font.base_font = base_horror
		horror_font.spacing_glyph = 4
		horror_font.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.22, 1.0), Vector2.ZERO)

	panel = PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 40
	panel.offset_right = -40
	panel.offset_top = -170
	panel.offset_bottom = -20
	normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.05, 0.05, 0.1, 0.88)
	normal_style.border_color = Color(1, 1, 1, 0.8)
	normal_style.set_border_width_all(2)
	normal_style.set_corner_radius_all(8)
	normal_style.set_content_margin_all(14)

	horror_style = StyleBoxFlat.new()
	horror_style.bg_color = Color(0.02, 0.01, 0.02, 0.96)
	horror_style.border_color = Color(0.42, 0.08, 0.10, 0.88)
	horror_style.set_border_width_all(2)
	horror_style.set_corner_radius_all(4)
	horror_style.set_content_margin_all(14)

	panel.add_theme_stylebox_override("panel", normal_style)
	add_child(panel)

	var box := VBoxContainer.new()
	panel.add_child(box)

	name_label = Label.new()
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	box.add_child(name_label)

	text_label = RichTextLabel.new()
	text_label.bbcode_enabled = true
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_label.add_theme_font_size_override("normal_font_size", 20)
	box.add_child(text_label)

	hint_label = Label.new()
	hint_label.text = "[Click / Space / Enter] tiếp tục"
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.modulate = Color(1, 1, 1, 0.6)
	box.add_child(hint_label)


# lines: [{"name": "Thu", "text": "..."}, ...]
# Optional keys: "name_color": Color, "text_color": Color, "speed": float
func start(dialog_lines: Array) -> void:
	lines = dialog_lines
	index = 0
	visible = true
	_show_line()


func _show_line() -> void:
	var line: Dictionary = lines[index]
	var speaker: String = line.get("name", "")
	var is_horror: bool = bool(line.get("horror", false))
	name_label.text = speaker
	line_changed.emit(speaker)
	name_label.visible = not name_label.text.is_empty()

	if is_horror:
		panel.add_theme_stylebox_override("panel", horror_style)
		if horror_font:
			name_label.add_theme_font_override("font", horror_font)
			text_label.add_theme_font_override("normal_font", horror_font)
		name_label.add_theme_font_size_override("font_size", 24)
		name_label.add_theme_color_override("font_color", line.get("name_color", Color(0.68, 0.18, 0.22)))
		text_label.add_theme_font_size_override("normal_font_size", 27)
		text_label.add_theme_color_override("default_color", line.get("text_color", Color(0.66, 0.56, 0.58)))
		text_label.add_theme_color_override("font_outline_color", Color(0.01, 0.0, 0.01, 0.98))
		text_label.add_theme_constant_override("outline_size", 5)
		text_label.add_theme_color_override("font_shadow_color", Color(0.28, 0.02, 0.05, 0.85))
		text_label.add_theme_constant_override("shadow_offset_x", 2)
		text_label.add_theme_constant_override("shadow_offset_y", 3)
		text_label.text = "[shake rate=16.0 level=5 connected=0]%s[/shake]" % String(line["text"])
	else:
		panel.add_theme_stylebox_override("panel", normal_style)
		name_label.remove_theme_font_override("font")
		text_label.remove_theme_font_override("normal_font")
		name_label.add_theme_font_size_override("font_size", 22)
		name_label.add_theme_color_override("font_color", line.get("name_color", Color(1, 0.85, 0.4)))
		text_label.add_theme_font_size_override("normal_font_size", 20)
		text_label.add_theme_color_override("default_color", line.get("text_color", Color(0.96, 0.96, 0.98)))
		text_label.remove_theme_color_override("font_outline_color")
		text_label.remove_theme_constant_override("outline_size")
		text_label.remove_theme_color_override("font_shadow_color")
		text_label.text = String(line["text"])

	text_label.visible_ratio = 0.0
	typing = true
	if tween:
		tween.kill()
	var char_sec: float = float(line.get("speed", 0.03))
	tween = create_tween()
	tween.tween_property(text_label, "visible_ratio", 1.0, maxf(0.15, String(line["text"]).length() * char_sec))
	tween.finished.connect(func(): typing = false)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var advance := false
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select"):
		advance = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance = true
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
		advance = true
	if advance:
		get_viewport().set_input_as_handled()
		if typing:
			tween.kill()
			text_label.visible_ratio = 1.0
			typing = false
			return
		index += 1
		if index >= lines.size():
			visible = false
			dialog_finished.emit()
		else:
			_show_line()
