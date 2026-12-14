extends CanvasLayer

signal dialog_finished

var lines: Array = []
var index := 0
var typing := false

var name_label: Label
var text_label: RichTextLabel
var hint_label: Label
var tween: Tween


func _ready() -> void:
	layer = 10
	visible = false

	var panel := PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 40
	panel.offset_right = -40
	panel.offset_top = -170
	panel.offset_bottom = -20
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.1, 0.88)
	style.border_color = Color(1, 1, 1, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var box := VBoxContainer.new()
	panel.add_child(box)

	name_label = Label.new()
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	box.add_child(name_label)

	text_label = RichTextLabel.new()
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_label.add_theme_font_size_override("normal_font_size", 20)
	box.add_child(text_label)

	hint_label = Label.new()
	hint_label.text = "[Space / Enter] tiếp tục"
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.modulate = Color(1, 1, 1, 0.6)
	box.add_child(hint_label)


# lines: [{"name": "Thu", "text": "..."}, ...]
func start(dialog_lines: Array) -> void:
	lines = dialog_lines
	index = 0
	visible = true
	_show_line()


func _show_line() -> void:
	var line: Dictionary = lines[index]
	name_label.text = line["name"]
	text_label.text = line["text"]
	text_label.visible_ratio = 0.0
	typing = true
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(text_label, "visible_ratio", 1.0, line["text"].length() * 0.03)
	tween.finished.connect(func(): typing = false)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select"):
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
