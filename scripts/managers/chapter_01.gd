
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

	$DoorKitchen.body_entered.connect(_on_door_kitchen_entered)

	if SceneTransition.returning_from_kitchen:
		SceneTransition.returning_from_kitchen = false
		intro_done = true
		girl.position = Vector2(540, 320)
		girl.control_enabled = true
		man.visible = false
		man.global_position = $DoorKitchen.global_position
		await get_tree().create_timer(0.5).timeout
		man.visible = true
		man.target = girl
		man.start_chasing()
		return

	man.start_intro(girl)


func _on_man_attack_started() -> void:
	girl.play_intro_defense()


func _on_girl_defense_finished() -> void:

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


func _on_door_kitchen_entered(body: Node) -> void:
	if body == girl and intro_done:
		girl.control_enabled = false
		SceneTransition.change_scene("res://scenes/chapters/chapter_01/kitten.tscn")
