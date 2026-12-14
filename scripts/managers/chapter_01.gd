
extends Node2D

const DialogBox := preload("res://scripts/ui/dialog_box.gd")

const INTRO_DIALOG := [
	{"name": "Ba Thu", "text": "Con bé này, còn dám bỏ chạy hả? Đứng lại đó!"},
	{"name": "Thu", "text": "Con xin bà... con không làm gì sai cả."},
	{"name": "Ba Thu", "text": "Im ngay! Hôm nay đừng hòng thoát khỏi căn nhà này."},
	{"name": "Thu", "text": "Con phải đi... con sẽ không để bà bắt lại đâu."},
]

var dialog: CanvasLayer
var intro_done := false

@onready var girl = $Thu
@onready var man = $BaThu


func _ready() -> void:
	girl.control_enabled = false
	man.attack_started.connect(_on_man_attack_started)
	girl.defense_finished.connect(_on_girl_defense_finished)
	man.target_hit.connect(_on_man_target_hit)

	dialog = DialogBox.new()
	add_child(dialog)
	dialog.dialog_finished.connect(_on_dialog_finished)

	man.start_intro(girl)


func _on_man_attack_started() -> void:
	girl.play_intro_defense()


func _on_girl_defense_finished() -> void:
	# Đòn mở màn xong: hai người đối thoại, rồi mới cho chơi.
	if dialog.visible:
		return
	if not intro_done:
		dialog.start(INTRO_DIALOG)
	else:
		girl.control_enabled = true


func _on_dialog_finished() -> void:
	intro_done = true
	girl.control_enabled = true
	man.start_chasing()


func _on_man_target_hit() -> void:

	girl.play_intro_defense()
