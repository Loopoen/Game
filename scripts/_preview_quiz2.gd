extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _paper_cfg() -> Dictionary:
	return {
		"kind": "order", "theme": "paper", "badge_text": "TEST", "tile_style": "word",
		"title": "Chữ viết dưới nền nhà", "subtitle": "x", "clue": "x", "slots_caption": "x", "tray_caption": "x",
		"slot_size": Vector2(96, 62), "slot_gap": 8,
		"items": [{"label": "ĐỪNG"}, {"label": "NGHE"}, {"label": "LỜI"}, {"label": "NGỌT"}, {"label": "CỦA"}, {"label": "THỨ"}, {"label": "DƯỚI"}, {"label": "SÔNG"}, {"label": "HÃY"}, {"label": "BÊN"}],
		"solution": [0, 1, 2, 3, 4, 5, 6, 7], "primary_text": "Ghép câu",
		"hints": ["h1"], "wrong_text": "sai", "incomplete_text": "thiếu", "success_text": "đúng",
	}

func _stone_cfg() -> Dictionary:
	return {
		"kind": "lock", "theme": "stone", "badge_text": "TEST", "show_names": false,
		"title": "Đá", "subtitle": "x", "clue": "x",
		"symbols": [
			{"label": "a", "icon": "moon", "color": Color.WHITE}, {"label": "b", "icon": "mist", "color": Color.WHITE},
			{"label": "c", "icon": "flame", "color": Color.WHITE}, {"label": "d", "icon": "water", "color": Color.WHITE},
			{"label": "e", "icon": "eye", "color": Color.WHITE}, {"label": "f", "icon": "leaf", "color": Color.WHITE},
		],
		"solution": [4, 1, 0, 2], "primary_text": "x", "hints": ["h"], "wrong_text": "sai", "success_text": "đúng",
	}

func _night_cfg() -> Dictionary:
	return {
		"kind": "sequence", "theme": "nightmare", "badge_text": "TEST", "can_close": false,
		"title": "Đêm", "subtitle": "x", "clue": "x",
		"symbols": [{"label": "MIỆNG", "color": Color.WHITE}, {"label": "MẮT", "color": Color.WHITE}, {"label": "TAY", "color": Color.WHITE}, {"label": "CHÂN", "color": Color.WHITE}],
		"solution": [2, 0, 3, 1, 2, 0], "flash_duration": 0.12, "gap_duration": 0.06,
		"watch_text": "x", "input_text": "x", "wrong_text": "sai", "success_text": "đúng",
	}

func _run() -> void:
	var Overlay := load("res://scripts/puzzles/puzzle_overlay.gd")
	# 1) paper: eyes screenshot + wrong then auto hide hands + solve
	var ov = Overlay.new()
	root.add_child(ov)
	await process_frame
	ov.open(_paper_cfg())
	await create_timer(4.5).timeout
	await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/quiz_eyes.png")
	print("eyes alive: ", ov._ambient._eyes.size())
	ov._on_primary_pressed()  # incomplete -> wrong
	print("after wrong: wrong_count=", ov._wrong_count, " hands_visible=", ov._hand_left.visible, " dread=", ov._ambient.dread)
	await create_timer(1.2).timeout
	print("after 1.2s: hands_visible=", ov._hand_left.visible, " off_l=", ov._hand_left.offset_left)

	var got := [false]
	ov.solved.connect(func(): got[0] = true)
	for i in range(8):
		ov._slots[i] = i
	ov._after_order_change()
	await create_timer(1.7).timeout
	print("paper solved emitted: ", got[0], " active: ", ov._active)
	ov.queue_free()
	await process_frame

	# 2) stone: wrong then correct
	ov = Overlay.new()
	root.add_child(ov)
	await process_frame
	ov.open(_stone_cfg())
	await create_timer(0.3).timeout
	ov._on_primary_pressed()
	await create_timer(0.2).timeout
	print("stone wrong: wrong_count=", ov._wrong_count)
	ov._lock_current = [4, 1, 0, 2]
	got = [false]
	ov.solved.connect(func(): got[0] = true)
	ov._on_primary_pressed()
	await create_timer(1.7).timeout
	print("stone solved emitted: ", got[0])
	ov.queue_free()
	await process_frame

	# 3) nightmare: wait playback then input wrong then right
	ov = Overlay.new()
	root.add_child(ov)
	await process_frame
	ov.open(_night_cfg())
	await create_timer(2.0).timeout
	print("seq accepting: ", ov._seq_accepting)
	ov._on_seq_pressed(0)  # wrong first input
	await create_timer(0.2).timeout
	print("night wrong: wrong_count=", ov._wrong_count, " accepting=", ov._seq_accepting)
	await create_timer(2.0).timeout
	print("night replay accepting: ", ov._seq_accepting)
	got = [false]
	ov.solved.connect(func(): got[0] = true)
	for idx in [2, 0, 3, 1, 2, 0]:
		ov._on_seq_pressed(idx)
		await process_frame
	await create_timer(1.7).timeout
	print("night solved emitted: ", got[0])
	ov.queue_free()
	await process_frame
	quit()
