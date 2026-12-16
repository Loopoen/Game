extends Node2D

@onready var girl = $Thu
@onready var man = $BaThu


func _ready() -> void:
	girl.control_enabled = true
	man.target_hit.connect(_on_man_target_hit)
	girl.defense_finished.connect(_on_girl_defense_finished)
	$DoorHouse.body_entered.connect(_on_door_house_entered)

	man.visible = false
	man.global_position = $DoorHouse.global_position
	await get_tree().create_timer(0.5).timeout
	man.visible = true
	man.target = girl
	man.start_chasing()


func _on_man_target_hit() -> void:
	girl.play_intro_defense()


func _on_girl_defense_finished() -> void:
	girl.control_enabled = true


func _on_door_house_entered(body: Node) -> void:
	if body == girl:
		girl.control_enabled = false
		SceneTransition.returning_from_kitchen = true
		SceneTransition.change_scene("res://scenes/chapters/chapter_01/house.tscn")
