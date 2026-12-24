extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var Overlay := load("res://scripts/puzzles/puzzle_overlay.gd")
	var cfgs := {
		"paper": {
			"kind": "order", "theme": "paper", "badge_text": "MẢNH GIẤY RÁCH DƯỚI NỀN", "tile_style": "word",
			"title": "Chữ viết dưới nền nhà",
			"subtitle": "Tám mảnh chữ lạnh buốt, nét bút run như có ai vừa viết vừa ngoái nhìn ra cửa… Hai mảnh lạc từ một dòng khác rách lẫn vào.",
			"clue": "“Mực chưa kịp khô… mùi tanh lạnh bốc lên từ mặt giấy.”\nHai mảnh chữ không thuộc về câu này. Ghép 8 mảnh còn lại thành một lời hoàn chỉnh — trước khi bóng đen ngoài cửa kịp tới.",
			"slots_caption": "Ghép lại lời cảnh báo",
			"tray_caption": "Chọn mảnh chữ rồi bấm vào ô để đặt — chuột phải để trả lại khay",
			"empty_label": "___", "slot_size": Vector2(96, 62), "slot_gap": 8,
			"items": [{"label": "ĐỪNG"}, {"label": "NGHE"}, {"label": "LỜI"}, {"label": "NGỌT"}, {"label": "CỦA"}, {"label": "THỨ"}, {"label": "DƯỚI"}, {"label": "SÔNG"}, {"label": "HÃY"}, {"label": "BÊN"}],
			"solution": [0, 1, 2, 3, 4, 5, 6, 7], "primary_text": "Ghép câu",
			"hints": ["Lời mở đầu là một tiếng gào nghẹn trong cổ họng: “ĐỪNG…”", "Sau “lời” là vị ngọt giả tạo đến rợn người: “NGỌT”.", "“Thứ” ấy trồi lên từ bùn đen — hai chữ DƯỚI, SÔNG khép lại câu.", "Hai mảnh thừa (“HÃY”, “BÊN”) như bị ai cố tình nhét vào để đánh lạc hướng."],
			"incomplete_text": "Còn ô trống… Lời cảnh báo chưa trọn thì thứ dưới sông vẫn còn nghe được tiếng em.",
			"wrong_text": "Câu vừa ghép nghe như có ai đọc ngược lại sau gáy… Hai mảnh thừa vẫn nằm trong khay, đọc lại cho đúng nhịp.",
			"success_text": "“ĐỪNG NGHE LỜI NGỌT CỦA THỨ DƯỚI SÔNG” — nét chữ cuối run lên, mực đen ngấm lan như có ai vừa áp bàn tay lạnh lên mặt giấy…",
		},
		"kitchen": {
			"kind": "order", "theme": "kitchen", "badge_text": "KỆ GIA VỊ TRONG BẾP", "tile_style": "jar",
			"title": "Kệ gia vị của mẹ",
			"subtitle": "Đêm qua có ai đó đã lục kệ gia vị. Năm hũ bị xếp lộn xộn, còn hũ đường thì biến mất. Xếp lại đúng thói quen của mẹ để tìm nó… nhưng đừng quay đầu lại.",
			"clue": "Tờ giấy ghim mép tủ, nét chữ nguệch ngoạc không giống của mẹ: “Nước mắm đứng ngay bên phải hũ đường • Ớt bột đứng ngoài cùng bên phải • Muối đứng bên trái mì chính • Giữa nước mắm và ớt bột có đúng một hũ khác.”\nMép giấy ố vàng như bị nước dơ thấm vào. (Thứ tự tính từ trái sang phải)",
			"slots_caption": "Thói quen xếp kệ của mẹ (từ trái sang phải)",
			"tray_caption": "Chọn hũ rồi bấm vào ô để đặt — bấm để đổi chỗ hoặc chuột phải để trả về khay",
			"empty_label": "?", "slot_size": Vector2(138, 102), "slot_gap": 14,
			"items": [{"label": "Nước mắm"}, {"label": "Muối"}, {"label": "Đường"}, {"label": "Mì chính"}, {"label": "Ớt bột"}],
			"solution": [1, 2, 0, 3, 4], "primary_text": "Kiểm tra",
			"hints": ["Hũ ớt bột đỏ sẫm phải nằm ngoài cùng bên phải — ô số 5.", "Giữa nước mắm và ớt bột có đúng một hũ khác, nên nước mắm chỉ có thể ở ô số 3.", "Nước mắm đứng ngay bên phải hũ đường → hũ đường ở ô số 2.", "Còn lại ô số 1 và số 4 cho muối và mì chính; muối đứng bên trái mì chính."],
			"incomplete_text": "Còn hũ trống trên kệ kìa… Xếp đủ năm hũ đi rồi hẵng nhìn xuống gầm tủ.",
			"wrong_text": "Sai rồi… Kệ gỗ rung khẽ như có ai vụng về đặt lại từ phía sau. Đọc lại tờ giấy ghim mép tủ xem.",
			"success_text": "Kệ gia vị đã đúng thứ tự mẹ vẫn xếp — từ sau hũ đường, một hơi thở lạnh phả ra: “Ngoan lắm…”",
		},
		"stone": {
			"kind": "lock", "theme": "stone", "badge_text": "BIA ĐÁ NGÃ BA", "can_close": true, "show_names": false,
			"title": "Phiến đá ngã ba âm",
			"subtitle": "Bốn vòng đá run lên như có vật gì cựa quậy. Chỉ 4 trong 6 ký hiệu là đúng — theo thứ tự lời khắc đã ố máu.",
			"clue": "“Kẻ chưa một lần chớp mắt, từ đáy sông đen trồi lên, đứng trước,\nKẻ nuốt chửng mọi lối đi, không để lại dấu chân, đứng thứ hai,\nKẻ bị xé nát, chỉ còn một mảnh trên trời, đứng thứ ba,\nKẻ sưởi ấm lữ khách rồi thiêu rụi họ trong đêm, đứng cuối.”",
			"symbols": [
				{"label": "Trăng khuyết", "icon": "moon", "color": Color(0.82, 0.88, 1.0)},
				{"label": "Sương mù", "icon": "mist", "color": Color(0.62, 0.78, 0.92)},
				{"label": "Lửa", "icon": "flame", "color": Color(1.0, 0.72, 0.30)},
				{"label": "Giọt nước", "icon": "water", "color": Color(0.32, 0.58, 0.84)},
				{"label": "Con mắt", "icon": "eye", "color": Color(0.88, 0.40, 0.40)},
				{"label": "Chiếc lá", "icon": "leaf", "color": Color(0.55, 0.85, 0.55)},
			],
			"solution": [4, 1, 0, 2], "primary_text": "Chạm vào phiến đá",
			"hints": ["Ký hiệu đầu tiên là con mắt — kẻ đã không rời mắt khỏi em từ dưới dòng sông đen.", "Hai ký hiệu kế tiếp là sương mù và vầng trăng khuyết.", "Ký hiệu cuối cùng là ngọn lửa.", "Hai ký hiệu thừa (giọt nước, chiếc lá) không được dùng."],
			"wrong_text": "Phiến đá rung lên, bốn vòng ký hiệu nghiến vào nhau rồi im bặt… Dưới mặt đá, có tiếng gì đó cào nhẹ.",
			"success_text": "Phiến đá nứt toác — bốn vòng ký hiệu khép vào nhau, màn sương trước lối giữa tách ra như một cái miệng đang mở!",
		},
		"nightmare": {
			"kind": "sequence", "theme": "nightmare", "badge_text": "ÁC MỘNG", "can_close": false,
			"title": "Giằng khỏi bàn tay nó",
			"subtitle": "Sáu lần bàn tay lóe lên trong bóng tối (có bàn tay lóe lại lần nữa). Chúng đang bò lên giường — nhớ thật kỹ rồi nhấn lại đúng thứ tự để giằng ra!",
			"clue": "“Nó không vội… Nó nhớ từng bàn tay đã chạm vào cô. Và nó vẫn đang chờ bàn tay cuối cùng.”",
			"symbols": [
				{"label": "MIỆNG", "color": Color(0.95, 0.52, 0.45)},
				{"label": "MẮT", "color": Color(0.62, 0.78, 1.0)},
				{"label": "TAY", "color": Color(0.98, 0.86, 0.50)},
				{"label": "CHÂN", "color": Color(0.62, 0.90, 0.72)},
			],
			"solution": [2, 0, 3, 1, 2, 0], "flash_duration": 0.46, "gap_duration": 0.18,
			"watch_text": "Chúng đang bò tới… Ghi nhớ thứ tự từng bàn tay lóe sáng…",
			"input_text": "Chúng sắp chạm vào em! Nhấn lại đúng thứ tự để giằng ra!",
			"wrong_text": "Những ngón tay siết chặt hơn, lạnh buốt… Nhìn lại thứ tự đi!",
			"success_text": "Thu vùng mạnh một cái — các bàn tay khựng lại trong chốc lát…",
		},
	}
	for key in cfgs.keys():
		var ov = Overlay.new()
		root.add_child(ov)
		await process_frame
		ov.open(cfgs[key])
		await create_timer(1.3).timeout
		await process_frame
		var img := root.get_viewport().get_texture().get_image()
		if img:
			img.save_png("/tmp/quiz_%s.png" % key)
		ov._shake_stage()
		await create_timer(0.18).timeout
		await process_frame
		img = root.get_viewport().get_texture().get_image()
		if img:
			img.save_png("/tmp/quiz_%s_wrong.png" % key)
		ov.queue_free()
		await process_frame
	quit()
