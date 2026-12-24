extends CanvasLayer
## Hệ thống câu đố dùng chung cho AdventureOfThu.
## Giao diện minh họa vẽ tay toàn màn hình theo 4 bối cảnh:
##  - "kitchen":   tủ gỗ gia vị của mẹ với 5 hũ vẽ tay & tờ giấy ghim mép tủ.
##  - "paper":     mặt bàn gỗ cũ với các mảnh giấy xé rách & ánh nến.
##  - "stone":     bia đá hoa sen rêu phong nơi ngã ba âm với vòng cổ ngữ phát sáng.
##  - "nightmare": vực ác mộng đỏ sẫm với 4 ấn ký khắc gỗ & thanh hạt tiến độ.

signal solved
signal closed

const ASSET_DIR := "res://assets/ui/puzzles/"
const FONT_SERIF_BOLD := "res://assets/fonts/Yrsa-Bold.ttf"
const FONT_SERIF_MED := "res://assets/fonts/Yrsa-Medium.ttf"
const FONT_SERIF_ITALIC := "res://assets/fonts/Yrsa-Italic.ttf"
const FONT_SANS := "res://assets/fonts/Lato-Regular.ttf"
const FONT_SANS_BOLD := "res://assets/fonts/Lato-Bold.ttf"
const FONT_HORROR := "res://assets/fonts/horror_whisper.ttf"
const HAND_REACH_PATH := "res://assets/characters/WaterEntity/hands/hand_reach.png"
const HAND_GRAB_PATH := "res://assets/characters/WaterEntity/hands/hand_grab.png"
const ROMAN_NUMERALS: Array[String] = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII"]
const STAGE_SIZE := Vector2(1152.0, 648.0)


static func _safe_load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


static func _safe_load_font(path: String) -> Font:
	if ResourceLoader.exists(path):
		return load(path) as Font
	return null


static func _make_palette(theme_id: String) -> Dictionary:
	match theme_id:
		"kitchen":
			return {
				"id": "kitchen",
				"wash": Color(0.05, 0.028, 0.015, 0.24),
				"particle": Color(1.0, 0.84, 0.48),
				"eyes": Color(0.92, 0.80, 0.48),
				"title": Color(1.0, 0.93, 0.76),
				"subtitle": Color(0.90, 0.82, 0.69, 0.92),
				"clue": Color(0.20, 0.115, 0.06, 0.96),
				"caption": Color(0.90, 0.80, 0.64, 0.88),
				"accent": Color(0.98, 0.80, 0.44),
				"primary_bg": Color(0.46, 0.27, 0.11, 0.94),
				"primary_hover": Color(0.58, 0.35, 0.15, 0.98),
				"primary_border": Color(0.98, 0.80, 0.45, 0.96),
				"primary_text": Color(1.0, 0.96, 0.85),
				"btn_bg": Color(0.09, 0.055, 0.032, 0.84),
				"btn_hover": Color(0.19, 0.12, 0.07, 0.94),
				"btn_border": Color(0.76, 0.57, 0.32, 0.78),
				"btn_text": Color(0.95, 0.88, 0.76),
				"feedback_info": Color(0.94, 0.86, 0.72),
				"feedback_error": Color(1.0, 0.50, 0.40),
				"feedback_ok": Color(1.0, 0.88, 0.50),
				"vignette": Color(0.055, 0.028, 0.012, 1.0),
				"plate_bg": Color(0.09, 0.05, 0.025, 0.40),
				"plate_border": Color(0.98, 0.80, 0.45, 0.22),
			}
		"paper":
			return {
				"id": "paper",
				"wash": Color(0.04, 0.03, 0.024, 0.26),
				"particle": Color(0.94, 0.82, 0.62),
				"eyes": Color(0.90, 0.86, 0.70),
				"title": Color(0.98, 0.91, 0.75),
				"subtitle": Color(0.88, 0.80, 0.68, 0.92),
				"clue": Color(0.93, 0.86, 0.72, 0.94),
				"caption": Color(0.86, 0.78, 0.65, 0.84),
				"accent": Color(0.93, 0.78, 0.50),
				"primary_bg": Color(0.36, 0.24, 0.13, 0.94),
				"primary_hover": Color(0.48, 0.33, 0.18, 0.98),
				"primary_border": Color(0.93, 0.78, 0.50, 0.94),
				"primary_text": Color(1.0, 0.95, 0.84),
				"btn_bg": Color(0.09, 0.07, 0.048, 0.84),
				"btn_hover": Color(0.18, 0.14, 0.095, 0.94),
				"btn_border": Color(0.73, 0.60, 0.42, 0.74),
				"btn_text": Color(0.95, 0.89, 0.78),
				"feedback_info": Color(0.92, 0.85, 0.74),
				"feedback_error": Color(1.0, 0.50, 0.44),
				"feedback_ok": Color(0.99, 0.88, 0.54),
				"vignette": Color(0.02, 0.015, 0.01, 1.0),
				"plate_bg": Color(0.035, 0.024, 0.014, 0.40),
				"plate_border": Color(0.93, 0.78, 0.50, 0.22),
			}
		"nightmare":
			return {
				"id": "nightmare",
				"wash": Color(0.01, 0.0, 0.02, 0.06),
				"particle": Color(0.76, 0.64, 0.86),
				"eyes": Color(0.95, 0.62, 0.66),
				"title": Color(0.99, 0.84, 0.81),
				"subtitle": Color(0.86, 0.76, 0.80, 0.92),
				"clue": Color(0.90, 0.79, 0.82, 0.92),
				"caption": Color(0.86, 0.76, 0.80, 0.88),
				"accent": Color(0.96, 0.46, 0.46),
				"primary_bg": Color(0.32, 0.09, 0.14, 0.92),
				"primary_hover": Color(0.45, 0.14, 0.20, 0.98),
				"primary_border": Color(0.94, 0.48, 0.48, 0.92),
				"primary_text": Color(1.0, 0.90, 0.88),
				"btn_bg": Color(0.18, 0.06, 0.10, 0.86),
				"btn_hover": Color(0.29, 0.10, 0.16, 0.96),
				"btn_border": Color(0.84, 0.38, 0.44, 0.84),
				"btn_text": Color(0.98, 0.89, 0.90),
				"feedback_info": Color(0.93, 0.84, 0.86),
				"feedback_error": Color(1.0, 0.40, 0.40),
				"feedback_ok": Color(1.0, 0.88, 0.56),
				"vignette": Color(0.025, 0.0, 0.035, 1.0),
				"plate_bg": Color(0.045, 0.012, 0.035, 0.44),
				"plate_border": Color(0.94, 0.48, 0.48, 0.24),
			}
		_: # "stone"
			return {
				"id": "stone",
				"wash": Color(0.02, 0.04, 0.07, 0.22),
				"particle": Color(0.72, 0.89, 1.0),
				"eyes": Color(0.70, 0.90, 1.0),
				"title": Color(0.91, 0.96, 1.0),
				"subtitle": Color(0.78, 0.86, 0.94, 0.92),
				"clue": Color(0.83, 0.90, 0.97, 0.94),
				"caption": Color(0.78, 0.87, 0.95, 0.90),
				"accent": Color(0.66, 0.87, 1.0),
				"primary_bg": Color(0.11, 0.22, 0.33, 0.94),
				"primary_hover": Color(0.17, 0.32, 0.46, 0.98),
				"primary_border": Color(0.66, 0.87, 1.0, 0.95),
				"primary_text": Color(0.94, 0.98, 1.0),
				"btn_bg": Color(0.055, 0.095, 0.14, 0.84),
				"btn_hover": Color(0.12, 0.19, 0.27, 0.94),
				"btn_border": Color(0.49, 0.67, 0.82, 0.76),
				"btn_text": Color(0.86, 0.93, 0.98),
				"feedback_info": Color(0.84, 0.91, 0.97),
				"feedback_error": Color(1.0, 0.52, 0.48),
				"feedback_ok": Color(0.76, 0.96, 0.82),
				"vignette": Color(0.01, 0.022, 0.04, 1.0),
				"plate_bg": Color(0.025, 0.045, 0.065, 0.36),
				"plate_border": Color(0.66, 0.87, 1.0, 0.20),
			}


class _AmbientFX extends Control:
	var particle_color := Color(1.0, 0.85, 0.50)
	var eye_color := Color(0.86, 0.84, 0.62)
	var error_flash := 0.0
	var success_flash := 0.0
	var dread := 0.0
	var _time := 0.0
	var _particles: Array[Dictionary] = []
	var _burst: Array = []
	var _eyes: Array[Dictionary] = []
	var _next_eye_time := 1.8
	var _next_flicker_time := 3.2
	var _flicker := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i in range(30):
			_particles.append({
				"x": randf(),
				"y": randf(),
				"r": randf_range(1.2, 2.9),
				"vx": randf_range(-0.009, 0.009),
				"vy": randf_range(-0.024, -0.006),
				"phase": randf() * TAU,
				"alpha": randf_range(0.14, 0.40),
			})

	func reset_mood() -> void:
		dread = 0.0
		error_flash = 0.0
		success_flash = 0.0
		_flicker = 0.0
		_eyes.clear()
		_burst.clear()
		_next_eye_time = randf_range(1.4, 3.2)
		_next_flicker_time = randf_range(2.0, 4.6)

	func spawn_success_burst(at: Vector2, accent: Color) -> void:
		_burst.clear()
		for i in range(64):
			var ang := randf() * TAU
			var spd := randf_range(0.14, 0.56)
			# Tàn lửa nhợt nhạt thay vì pháo hoa rực rỡ
			var col := accent.lerp(Color(0.86, 0.88, 0.96), randf_range(0.0, 0.65)) if randf() < 0.7 else Color(0.94, 0.96, 1.0)
			var life := randf_range(0.75, 1.5)
			_burst.append({
				"x": at.x,
				"y": at.y,
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd * 0.82 - randf_range(0.02, 0.14),
				"life": life,
				"max_life": life,
				"size": randf_range(1.3, 3.4),
				"col": col,
			})

	func _spawn_eyes() -> void:
		if _eyes.size() >= 3:
			return
		var life := randf_range(2.8, 4.8)
		_eyes.append({
			"x": randf_range(0.08, 0.92),
			"y": randf_range(0.10, 0.88),
			"gap": randf_range(11.0, 24.0),
			"r": randf_range(3.6, 6.2),
			"life": life,
			"max_life": life,
			"phase": randf() * TAU,
			"blink_at": randf_range(0.35, 0.72),
		})

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_time += delta
		error_flash = maxf(0.0, error_flash - delta * 2.2)
		success_flash = maxf(0.0, success_flash - delta * 1.4)
		dread = maxf(0.0, dread - delta * 0.085)
		_flicker = maxf(0.0, _flicker - delta * 4.2)

		_next_flicker_time -= delta
		if _next_flicker_time <= 0.0:
			_flicker = 1.0
			_next_flicker_time = maxf(1.4, randf_range(3.4, 8.5) - dread * 4.0)

		_next_eye_time -= delta
		if _next_eye_time <= 0.0:
			_spawn_eyes()
			_next_eye_time = maxf(1.6, randf_range(4.2, 9.5) - dread * 5.0)

		if not _eyes.is_empty():
			var kept_eyes: Array[Dictionary] = []
			for e in _eyes:
				e["life"] = float(e["life"]) - delta
				if float(e["life"]) > 0.0:
					kept_eyes.append(e)
			_eyes = kept_eyes

		for p in _particles:
			p["x"] = float(p["x"]) + (float(p["vx"]) + sin(_time * 0.9 + float(p["phase"])) * 0.003) * delta
			p["y"] = float(p["y"]) + float(p["vy"]) * delta
			if float(p["y"]) < -0.04:
				p["y"] = 1.04
				p["x"] = randf()
			if float(p["x"]) < -0.04:
				p["x"] = 1.04
			elif float(p["x"]) > 1.04:
				p["x"] = -0.04
		if not _burst.is_empty():
			var alive: Array = []
			for b in _burst:
				b["life"] = float(b["life"]) - delta
				if float(b["life"]) <= 0.0:
					continue
				b["x"] = float(b["x"]) + float(b["vx"]) * delta
				b["y"] = float(b["y"]) + float(b["vy"]) * delta
				b["vy"] = float(b["vy"]) + 0.44 * delta
				b["vx"] = float(b["vx"]) * maxf(0.0, 1.0 - 1.15 * delta)
				alive.append(b)
			_burst = alive
		queue_redraw()

	func _draw_edge_bleed(col: Color, strength: float, depth: float) -> void:
		if strength <= 0.01:
			return
		var steps := 16
		var step_size := depth / float(steps)
		for i in range(steps):
			var t := 1.0 - float(i) / float(steps)
			var c := Color(col.r, col.g, col.b, strength * t * t * 0.60)
			var off := float(i) * step_size
			draw_rect(Rect2(0.0, off, size.x, step_size + 1.0), c, true)
			draw_rect(Rect2(0.0, size.y - off - step_size - 1.0, size.x, step_size + 1.0), c, true)
			draw_rect(Rect2(off, 0.0, step_size + 1.0, size.y), c, true)
			draw_rect(Rect2(size.x - off - step_size - 1.0, 0.0, step_size + 1.0, size.y), c, true)

	func _draw() -> void:
		# Những đôi mắt lờ mờ trong bóng tối dõi theo người chơi
		for e in _eyes:
			var t := float(e["life"]) / float(e["max_life"])
			var fade := clampf(minf(1.0 - t, t) * 3.4, 0.0, 1.0)
			var blink := 1.0
			if absf((1.0 - t) - float(e["blink_at"])) < 0.04:
				blink = 0.10
			var pulse := 0.5 + 0.5 * sin(_time * 1.1 + float(e["phase"]))
			var a := fade * (0.46 + 0.28 * pulse + dread * 0.22)
			var ex := float(e["x"]) * size.x
			var ey := float(e["y"]) * size.y
			var gap := float(e["gap"])
			var r := float(e["r"])
			for side in [-1.0, 1.0]:
				var ec := Vector2(ex + side * gap, ey)
				draw_circle(ec, r * 3.6, Color(eye_color.r, eye_color.g, eye_color.b, a * 0.08))
				draw_circle(ec, r * 2.0, Color(eye_color.r, eye_color.g, eye_color.b, a * 0.14))
				draw_set_transform(ec, 0.0, Vector2(1.0, 0.60 * blink))
				draw_circle(Vector2.ZERO, r, Color(eye_color.r, eye_color.g, eye_color.b, a))
				var look := (size * 0.5 - ec).normalized() * r * 0.34
				draw_circle(look, r * 0.48, Color(0.02, 0.0, 0.012, a * 0.96))
				draw_circle(look + Vector2(-r * 0.16, -r * 0.16), r * 0.14, Color(1.0, 0.98, 0.92, a * 0.70))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		for p in _particles:
			var px := float(p["x"]) * size.x
			var py := float(p["y"]) * size.y
			var r := float(p["r"])
			var tw := 0.58 + 0.42 * sin(_time * 1.8 + float(p["phase"]))
			var a := float(p["alpha"]) * tw
			draw_circle(Vector2(px, py), r * 2.6, Color(particle_color.r, particle_color.g, particle_color.b, a * 0.16))
			draw_circle(Vector2(px, py), r, Color(particle_color.r, particle_color.g, particle_color.b, a))

		for b in _burst:
			var t := clampf(float(b["life"]) / float(b["max_life"]), 0.0, 1.0)
			var bx := float(b["x"]) * size.x
			var by := float(b["y"]) * size.y
			var col: Color = b["col"]
			var s := float(b["size"]) * (0.35 + 0.75 * t)
			draw_circle(Vector2(bx, by), s * 1.9, Color(col.r, col.g, col.b, t * 0.20))
			draw_circle(Vector2(bx, by), s, Color(col.r, col.g, col.b, t * 0.88))
			if s > 2.3:
				var arm := s * 2.4
				draw_line(Vector2(bx - arm, by), Vector2(bx + arm, by), Color(col.r, col.g, col.b, t * 0.45), 1.2, true)
				draw_line(Vector2(bx, by - arm), Vector2(bx, by + arm), Color(col.r, col.g, col.b, t * 0.45), 1.2, true)

		# Đèn dầu chập chờn tối sầm
		if _flicker > 0.0:
			var strobe := 0.50 + 0.50 * sin(_time * 46.0)
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.0, 0.006, _flicker * strobe * 0.46), true)

		# Lo sợ dâng lên như máu túa ra từ bốn mép màn hình, theo nhịp tim đập
		if dread > 0.01:
			var beat_phase := _time * 5.4
			var beat := pow(maxf(0.0, sin(beat_phase)), 6.0) + 0.55 * pow(maxf(0.0, sin(beat_phase + 0.85)), 6.0)
			var strength := dread * (0.32 + 0.68 * beat)
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.0, 0.012, dread * 0.15), true)
			_draw_edge_bleed(Color(0.46, 0.015, 0.03), strength, 190.0)

		if error_flash > 0.0:
			_draw_edge_bleed(Color(0.68, 0.05, 0.06), error_flash * 1.15, 130.0)

		if success_flash > 0.0:
			draw_circle(size * 0.5, maxf(size.x, size.y) * 0.62, Color(0.86, 0.90, 1.0, success_flash * 0.10))


class _WoodShelf extends Control:
	var slot_centers_x: Array[float] = []
	var font: Font

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		# Bóng đổ mềm dưới kệ gỗ
		draw_rect(Rect2(8.0, 12.0, size.x - 16.0, 26.0), Color(0, 0, 0, 0.42), true)
		draw_rect(Rect2(16.0, 10.0, size.x - 32.0, 30.0), Color(0, 0, 0, 0.16), true)
		# Hai giá đỡ gỗ khắc hai bên
		draw_colored_polygon(PackedVector2Array([
			Vector2(20.0, 18.0), Vector2(48.0, 18.0), Vector2(30.0, 40.0), Vector2(20.0, 40.0),
		]), Color(0.17, 0.095, 0.05, 1.0))
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x - 20.0, 18.0), Vector2(size.x - 48.0, 18.0), Vector2(size.x - 30.0, 40.0), Vector2(size.x - 20.0, 40.0),
		]), Color(0.17, 0.095, 0.05, 1.0))
		# Mặt trên sáng ánh đèn dầu
		var top_rect := Rect2(0.0, 0.0, size.x, 8.0)
		draw_rect(top_rect, Color(0.56, 0.36, 0.19, 1.0), true)
		draw_rect(Rect2(0.0, 0.0, size.x, 3.0), Color(0.72, 0.50, 0.28, 0.85), true)
		draw_line(Vector2(4.0, 1.0), Vector2(size.x - 4.0, 1.0), Color(0.95, 0.72, 0.42, 0.80), 1.4, true)
		# Mặt trước kệ gỗ
		var front := Rect2(0.0, 8.0, size.x, 16.0)
		draw_rect(front, Color(0.28, 0.17, 0.09, 1.0), true)
		draw_rect(Rect2(0.0, 20.0, size.x, 4.0), Color(0.17, 0.095, 0.05, 0.9), true)
		draw_rect(front, Color(0.12, 0.065, 0.03, 0.96), false, 1.8)
		draw_line(Vector2(16.0, 13.5), Vector2(size.x - 18.0, 14.2), Color(0.18, 0.10, 0.05, 0.55), 1.2)
		# Biển số đồng 1..5 nằm gọn trên mặt trước kệ (không che bảng tên hũ)
		var f := font if font else get_theme_default_font()
		for i in range(slot_centers_x.size()):
			var cx := slot_centers_x[i] - position.x
			var tag := Rect2(cx - 13.0, 8.0, 26.0, 15.0)
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.72, 0.54, 0.27, 0.98)
			sb.border_color = Color(0.24, 0.14, 0.055, 0.95)
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(4)
			sb.shadow_color = Color(0, 0, 0, 0.35)
			sb.shadow_size = 2
			sb.shadow_offset = Vector2(0, 1)
			draw_style_box(sb, tag)
			draw_line(Vector2(tag.position.x + 3.0, tag.position.y + 2.0), Vector2(tag.end.x - 3.0, tag.position.y + 2.0), Color(1.0, 0.90, 0.62, 0.55), 1.0)
			draw_string(f, Vector2(tag.position.x, tag.position.y + 11.5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, 10, Color(0.14, 0.08, 0.03, 0.98))


class _PushPin extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(24, 24)

	func _draw() -> void:
		var c := size * 0.5
		draw_circle(c + Vector2(1.5, 2.5), 7.5, Color(0, 0, 0, 0.42))
		draw_circle(c, 7.2, Color(0.74, 0.18, 0.14, 1.0))
		draw_arc(c, 7.2, 0.0, TAU, 20, Color(0.28, 0.07, 0.05, 0.85), 1.6)
		draw_circle(c + Vector2(-2.2, -2.2), 2.3, Color(1.0, 0.88, 0.80, 0.78))


class _ChevronButton extends Button:
	var pointing_up := true
	var accent := Color(0.76, 0.88, 0.98)
	var _hovered := false

	func _ready() -> void:
		mouse_entered.connect(func(): _hovered = true; queue_redraw())
		mouse_exited.connect(func(): _hovered = false; queue_redraw())

	func _draw() -> void:
		var c := size * 0.5
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.03, 0.055, 0.08, 0.72) if _hovered else Color(0.025, 0.045, 0.065, 0.56)
		sb.border_color = Color(accent.r, accent.g, accent.b, 0.92 if _hovered else 0.42)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(13)
		sb.shadow_color = Color(accent.r, accent.g, accent.b, 0.28 if _hovered else 0.10)
		sb.shadow_size = 6 if _hovered else 3
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var col := Color(1.0, 0.99, 0.95, 0.98) if _hovered else Color(accent.r, accent.g, accent.b, 0.88)
		var hw := 8.0
		var hh := 4.6
		var pts: PackedVector2Array
		if pointing_up:
			pts = PackedVector2Array([
				c + Vector2(0, -hh),
				c + Vector2(hw, hh),
				c + Vector2(0, hh * 0.25),
				c + Vector2(-hw, hh),
			])
		else:
			pts = PackedVector2Array([
				c + Vector2(0, hh),
				c + Vector2(hw, -hh),
				c + Vector2(0, -hh * 0.25),
				c + Vector2(-hw, -hh),
			])
		draw_colored_polygon(pts, col)


class _ProgressOrbs extends Control:
	var total_steps := 0
	var filled_count := 0
	var active_index := -1
	var active_color := Color(1.0, 0.88, 0.52)
	var _time := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if not is_visible_in_tree() or total_steps <= 0:
			return
		_time += delta
		queue_redraw()

	func _draw() -> void:
		if total_steps <= 0:
			return
		var spacing := 38.0
		var total_w := float(total_steps - 1) * spacing
		var cx0 := size.x * 0.5 - total_w * 0.5
		var cy := size.y * 0.5
		if total_steps > 1:
			draw_line(Vector2(cx0, cy), Vector2(cx0 + total_w, cy), Color(0.78, 0.46, 0.46, 0.24), 3.0, true)
			draw_line(Vector2(cx0, cy), Vector2(cx0 + total_w, cy), Color(1.0, 0.88, 0.70, 0.16), 1.2, true)
		for i in range(total_steps):
			var p := Vector2(cx0 + i * spacing, cy)
			if i == active_index:
				var pulse := 0.5 + 0.5 * sin(_time * 5.2)
				draw_circle(p, 16.0 + pulse * 2.5, Color(active_color.r, active_color.g, active_color.b, 0.12 + pulse * 0.10))
				draw_circle(p, 12.5, Color(active_color.r, active_color.g, active_color.b, 0.30))
				draw_arc(p, 12.5, 0.0, TAU, 26, Color(active_color.r, active_color.g, active_color.b, 0.85), 1.4, true)
				draw_circle(p, 8.2, active_color)
				draw_circle(p + Vector2(-2.2, -2.2), 2.2, Color(1.0, 1.0, 0.94, 0.88))
				var arm := 15.0 + pulse * 2.0
				draw_line(p + Vector2(-arm, 0), p + Vector2(arm, 0), Color(active_color.r, active_color.g, active_color.b, 0.35), 1.2, true)
				draw_line(p + Vector2(0, -arm), p + Vector2(0, arm), Color(active_color.r, active_color.g, active_color.b, 0.35), 1.2, true)
			elif i < filled_count:
				draw_circle(p, 12.5, Color(1.0, 0.84, 0.48, 0.20))
				draw_circle(p, 9.2, Color(0.98, 0.84, 0.48, 0.98))
				draw_arc(p, 9.2, 0.0, TAU, 22, Color(1.0, 0.95, 0.76, 0.75), 1.2, true)
				draw_polyline(PackedVector2Array([p + Vector2(-4.0, 0.2), p + Vector2(-1.0, 3.2), p + Vector2(4.4, -3.4)]), Color(0.24, 0.13, 0.05, 0.95), 1.9, true)
			else:
				draw_circle(p, 9.0, Color(0.07, 0.03, 0.065, 0.86))
				draw_arc(p, 9.0, 0.0, TAU, 22, Color(0.80, 0.44, 0.46, 0.66), 1.6, true)
				draw_circle(p, 2.2, Color(0.80, 0.52, 0.52, 0.45))


class _JarTile extends Button:
	var caption := ""
	var jar_tex: Texture2D
	var label_font: Font
	var ghost := false
	var selected := false
	var is_slot := false
	var _hovered := false
	var _lift := 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		mouse_entered.connect(func(): _hovered = true; queue_redraw())
		mouse_exited.connect(func(): _hovered = false; queue_redraw())

	func _process(delta: float) -> void:
		var target := -6.0 if selected else (-3.0 if _hovered else 0.0)
		if absf(_lift - target) > 0.05:
			_lift = move_toward(_lift, target, delta * 70.0)
			queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		if ghost:
			var box := Rect2(cx - 47.0, 21.0, 94.0, size.y - 47.0)
			var box_bg := Color(1.0, 0.82, 0.46, 0.10) if _hovered else Color(0.04, 0.025, 0.015, 0.26)
			var box_bd := Color(0.98, 0.82, 0.46, 0.86) if _hovered else Color(0.88, 0.70, 0.42, 0.38)
			var sb := StyleBoxFlat.new()
			sb.bg_color = box_bg
			sb.border_color = box_bd
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(8)
			sb.shadow_color = Color(0, 0, 0, 0.28)
			sb.shadow_size = 5
			sb.shadow_offset = Vector2(0, 3)
			draw_style_box(sb, box)
			if _hovered:
				draw_circle(box.get_center(), 52.0, Color(1.0, 0.82, 0.40, 0.10))
			var col := Color(0.99, 0.85, 0.50, 0.92) if _hovered else Color(0.90, 0.72, 0.44, 0.46)
			draw_dashed_line(box.position + Vector2(4, 4), Vector2(box.end.x - 4, box.position.y + 4), col, 1.6, 6.0)
			draw_dashed_line(Vector2(box.end.x - 4, box.position.y + 4), box.end - Vector2(4, 4), col, 1.6, 6.0)
			draw_dashed_line(box.end - Vector2(4, 4), Vector2(box.position.x + 4, box.end.y - 4), col, 1.6, 6.0)
			draw_dashed_line(Vector2(box.position.x + 4, box.end.y - 4), box.position + Vector2(4, 4), col, 1.6, 6.0)
			var f := label_font if label_font else get_theme_default_font()
			var q_col := Color(0.99, 0.86, 0.54, 0.96) if _hovered else Color(0.92, 0.76, 0.48, 0.66)
			draw_string(f, Vector2(0.0, box.get_center().y + 13.0), "?", HORIZONTAL_ALIGNMENT_CENTER, size.x, 36, q_col)
			return

		var base_y := size.y - 22.0
		var lift := _lift
		# Bóng đổ mềm dưới đáy hũ
		draw_set_transform(Vector2(cx, base_y - 2.0), 0.0, Vector2(1.0, 0.26))
		draw_circle(Vector2.ZERO, 37.0 + (3.0 if selected else 0.0), Color(0, 0, 0, 0.46))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Hào quang vàng dịu khi đang chọn hoặc hover
		if selected:
			draw_circle(Vector2(cx, base_y - 58.0 + lift), 52.0, Color(1.0, 0.82, 0.36, 0.20))
			draw_circle(Vector2(cx, base_y - 58.0 + lift), 46.0, Color(1.0, 0.85, 0.42, 0.14))
			draw_arc(Vector2(cx, base_y - 58.0 + lift), 49.0, 0.0, TAU, 40, Color(1.0, 0.86, 0.48, 0.82), 2.2, true)
		elif _hovered:
			draw_circle(Vector2(cx, base_y - 58.0 + lift), 48.0, Color(1.0, 0.84, 0.48, 0.15))
			draw_arc(Vector2(cx, base_y - 58.0 + lift), 45.0, 0.0, TAU, 36, Color(1.0, 0.84, 0.48, 0.34), 1.4, true)

		if jar_tex:
			var aspect := jar_tex.get_size().x / maxf(1.0, jar_tex.get_size().y)
			var dh := size.y - 24.0
			var dw := dh * aspect
			draw_texture_rect(jar_tex, Rect2(cx - dw * 0.5, base_y - dh + lift, dw, dh), false)

		# Bảng tên gỗ sẫm viền đồng nằm gọn phía trên mép kệ (không đè lên số 1..5!)
		var plate_w := 98.0
		var plate_y := size.y - 22.0
		var plate := Rect2(cx - plate_w * 0.5, plate_y, plate_w, 21.0)
		var plate_sb := StyleBoxFlat.new()
		plate_sb.bg_color = Color(0.34, 0.20, 0.085, 0.97) if selected else Color(0.15, 0.088, 0.046, 0.95)
		plate_sb.border_color = Color(1.0, 0.85, 0.45, 0.98) if selected else Color(0.78, 0.60, 0.33, 0.82)
		plate_sb.set_border_width_all(1)
		plate_sb.set_corner_radius_all(5)
		plate_sb.shadow_color = Color(0, 0, 0, 0.42)
		plate_sb.shadow_size = 3
		plate_sb.shadow_offset = Vector2(0, 2)
		draw_style_box(plate_sb, plate)
		if selected:
			draw_line(Vector2(plate.position.x + 6.0, plate.position.y + 2.5), Vector2(plate.end.x - 6.0, plate.position.y + 2.5), Color(1.0, 0.95, 0.76, 0.55), 1.2, true)
		var font := label_font if label_font else get_theme_default_font()
		var fs := 13
		while fs > 9 and font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > plate.size.x - 10.0:
			fs -= 1
		draw_string(font, Vector2(plate.position.x, plate.position.y + 15.0), caption, HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, fs, Color(1.0, 0.94, 0.80, 0.98))


class _PaperTile extends Button:
	var caption := ""
	var scrap_tex: Texture2D
	var word_font: Font
	var item_seed := 0
	var ghost := false
	var selected := false
	var _hovered := false
	var _lift := 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		mouse_entered.connect(func(): _hovered = true; queue_redraw())
		mouse_exited.connect(func(): _hovered = false; queue_redraw())

	func _process(delta: float) -> void:
		var target := -5.0 if selected else (-2.5 if _hovered else 0.0)
		if absf(_lift - target) > 0.05:
			_lift = move_toward(_lift, target, delta * 55.0)
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var font := word_font if word_font else get_theme_default_font()
		if ghost:
			var g := r.grow(-3.0)
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.04, 0.03, 0.02, 0.32)
			sb.border_color = Color(0.95, 0.82, 0.56, 0.46) if _hovered else Color(0.86, 0.74, 0.52, 0.22)
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(6)
			sb.shadow_color = Color(0, 0, 0, 0.25)
			sb.shadow_size = 4
			sb.shadow_offset = Vector2(0, 2)
			draw_style_box(sb, g)
			var col := Color(0.98, 0.86, 0.60, 0.90) if _hovered else Color(0.88, 0.76, 0.54, 0.44)
			draw_dashed_line(g.position + Vector2(3, 3), Vector2(g.end.x - 3, g.position.y + 3), col, 1.5, 5.5)
			draw_dashed_line(Vector2(g.end.x - 3, g.position.y + 3), g.end - Vector2(3, 3), col, 1.5, 5.5)
			draw_dashed_line(g.end - Vector2(3, 3), Vector2(g.position.x + 3, g.end.y - 3), col, 1.5, 5.5)
			draw_dashed_line(Vector2(g.position.x + 3, g.end.y - 3), g.position + Vector2(3, 3), col, 1.5, 5.5)
			# Dấu cộng mờ ở giữa ô trống
			var gc := g.get_center()
			var plus_col := Color(0.95, 0.82, 0.56, 0.42 if _hovered else 0.20)
			draw_line(gc + Vector2(-7, 0), gc + Vector2(7, 0), plus_col, 1.6, true)
			draw_line(gc + Vector2(0, -7), gc + Vector2(0, 7), plus_col, 1.6, true)
			return

		var lift := _lift
		var tilt := sin(float(item_seed + 1) * 2.15) * 0.032
		var c := r.get_center() + Vector2(0.0, lift)
		var draw_r := Rect2(-r.size * 0.5 + Vector2(2.0, 2.0), r.size - Vector2(4.0, 4.0))

		draw_set_transform(c, tilt, Vector2.ONE)
		# Bóng đổ mềm dưới mảnh giấy
		draw_rect(Rect2(draw_r.position + Vector2(3.0, 5.0 - lift * 0.4), draw_r.size - Vector2(4.0, 4.0)), Color(0, 0, 0, 0.44), true)
		if selected:
			draw_rect(draw_r.grow(5.0), Color(1.0, 0.84, 0.42, 0.16), true)
			draw_rect(draw_r.grow(3.0), Color(1.0, 0.84, 0.42, 0.34), true)
		elif _hovered:
			draw_rect(draw_r.grow(3.0), Color(1.0, 0.86, 0.56, 0.18), true)

		if scrap_tex:
			var tint := Color(1.06, 1.03, 0.94, 1.0) if selected else (Color(1.03, 1.0, 0.95, 1.0) if _hovered else Color(0.98, 0.96, 0.92, 1.0))
			draw_texture_rect(scrap_tex, draw_r, false, tint)
		else:
			draw_rect(draw_r, Color(0.93, 0.86, 0.72, 0.98), true)

		if selected:
			draw_rect(draw_r.grow(1.0), Color(1.0, 0.84, 0.40, 0.95), false, 2.2)

		var fs := 20 if size.x >= 112.0 else 18
		while fs > 11 and font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > draw_r.size.x - 14.0:
			fs -= 1
		draw_string(font, Vector2(-size.x * 0.5, fs * 0.32), caption, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, Color(0.16, 0.10, 0.055, 0.98))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class _StoneDial extends Control:
	var dial_tex: Texture2D
	var rune_tex: Texture2D
	var accent := Color(0.7, 0.88, 1.0)
	var pulse := 0.0
	var _hovered := false
	var _time := 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		mouse_entered.connect(func(): _hovered = true; queue_redraw())
		mouse_exited.connect(func(): _hovered = false; queue_redraw())

	func _process(delta: float) -> void:
		_time += delta
		if pulse > 0.0:
			pulse = maxf(0.0, pulse - delta * 3.2)
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var rad := minf(size.x, size.y) * 0.48
		var breathe := 0.5 + 0.5 * sin(_time * 1.6)
		# Hào quang mềm phía sau vòng đá
		var ha := 0.10 + breathe * 0.05 + (0.16 if _hovered else 0.0) + pulse * 0.30
		draw_circle(c, rad + 14.0, Color(accent.r, accent.g, accent.b, ha * 0.55))
		draw_circle(c, rad + 7.0, Color(accent.r, accent.g, accent.b, ha))
		draw_circle(c + Vector2(0, 5.0), rad, Color(0, 0, 0, 0.46))

		var sc := 1.0 + pulse * 0.04 + (0.025 if _hovered else 0.0)
		if dial_tex:
			var ds := size * sc
			draw_texture_rect(dial_tex, Rect2(c - ds * 0.5, ds), false)
		else:
			draw_circle(c, rad, Color(0.10, 0.14, 0.18, 1.0))

		# Vòng sáng mảnh quanh viền khi hover / xoay
		var ring_a := 0.26 + pulse * 0.56 + (0.34 if _hovered else 0.0) + breathe * 0.08
		draw_arc(c, rad + 1.5, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, clampf(ring_a, 0.0, 0.95)), 1.4 + pulse * 1.8, true)

		if rune_tex:
			var rs := minf(size.x, size.y) * (0.54 + pulse * 0.08 + (0.03 if _hovered else 0.0))
			var halo_a := 0.18 + pulse * 0.35 + (0.16 if _hovered else 0.0) + breathe * 0.05
			draw_circle(c, minf(size.x, size.y) * 0.34, Color(accent.r, accent.g, accent.b, halo_a))
			var tint := Color(1.0 + pulse * 0.28, 1.0 + pulse * 0.28, 1.0 + pulse * 0.28, 0.96)
			draw_texture_rect(rune_tex, Rect2(c - Vector2(rs * 0.5, rs * 0.5), Vector2(rs, rs)), false, tint)


class _SigilOrb extends Button:
	var caption := ""
	var accent := Color.WHITE
	var sigil_tex: Texture2D
	var title_font: Font
	var lit := false
	var _hovered := false
	var _glow := 0.0
	var _time := 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		mouse_entered.connect(func(): _hovered = true; queue_redraw())
		mouse_exited.connect(func(): _hovered = false; queue_redraw())

	func _process(delta: float) -> void:
		_time += delta
		var target := 1.0 if lit else (0.36 if _hovered else 0.0)
		if absf(_glow - target) > 0.008:
			_glow = move_toward(_glow, target, delta * (8.0 if lit else 4.6))
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, 92.0)
		var ring_r := 82.0
		var breathe := 0.5 + 0.5 * sin(_time * 1.8)

		# Vòng hào quang tròn mềm (KHÔNG dùng khung chữ nhật thô)
		if _glow > 0.02:
			for k in range(5):
				var rr := ring_r * (0.84 + float(k) * 0.15 + _glow * 0.08 + breathe * 0.015)
				draw_circle(c, rr, Color(accent.r, accent.g, accent.b, _glow * (0.15 - float(k) * 0.024)))
		else:
			draw_circle(c, ring_r * 0.90, Color(accent.r, accent.g, accent.b, 0.045))

		# Đường viền tròn mảnh tỏa sáng khi lóe
		draw_circle(c, ring_r, Color(0.02, 0.012, 0.02, 0.44))
		draw_arc(c, ring_r, 0.0, TAU, 52, Color(accent.r, accent.g, accent.b, 0.30 + _glow * 0.66), 1.3 + _glow * 2.2, true)
		if _glow > 0.08:
			# Vòng xoay nét đứt quanh ấn ký khi sáng
			var rot := _time * 0.55
			for k in range(10):
				var a0 := rot + float(k) * TAU / 10.0
				draw_arc(c, ring_r + 6.0, a0, a0 + 0.30, 6, Color(accent.r, accent.g, accent.b, _glow * 0.52), 1.4, true)
			for k in range(3):
				var oa := -_time * 0.9 + float(k) * TAU / 3.0
				var op := c + Vector2(cos(oa), sin(oa)) * (ring_r + 6.0)
				draw_circle(op, 2.2, Color(accent.r, accent.g, accent.b, _glow * 0.85))

		if sigil_tex:
			var sc := 1.0 + _glow * 0.10
			var sz := 140.0 * sc
			var bright := 0.86 + _glow * 0.32
			draw_texture_rect(sigil_tex, Rect2(c - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), false, Color(bright, bright, bright, 0.88 + _glow * 0.12))

		var font := title_font if title_font else get_theme_default_font()
		var fs := 20
		while fs > 12 and font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 12.0:
			fs -= 1
		var tw := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 28.0
		var plate := Rect2(c.x - tw * 0.5, size.y - 31.0, tw, 26.0)
		var psb := StyleBoxFlat.new()
		psb.bg_color = Color(accent.r * 0.16, accent.g * 0.14, accent.b * 0.16, 0.42 + _glow * 0.22)
		psb.border_color = Color(accent.r, accent.g, accent.b, 0.26 + _glow * 0.52)
		psb.set_border_width_all(1)
		psb.set_corner_radius_all(13)
		draw_style_box(psb, plate)
		var t_col := Color(accent.r, accent.g, accent.b, 0.86 + _glow * 0.14)
		if lit:
			t_col = Color(1.0, 0.97, 0.90, 1.0)
		draw_string(font, Vector2(plate.position.x, plate.position.y + 18.5), caption, HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, fs, t_col)


class _PillButton extends Button:
	var icon_kind := ""
	var _hover := false
	var _scale_tw: Tween
	var _last_disabled := false

	func _ready() -> void:
		mouse_entered.connect(func(): _hover = true; queue_redraw(); _scale_to(1.035))
		mouse_exited.connect(func(): _hover = false; queue_redraw(); _scale_to(1.0))
		button_down.connect(func(): _scale_to(0.955))
		button_up.connect(func(): _scale_to(1.035 if _hover else 1.0))

	func _process(_delta: float) -> void:
		if disabled != _last_disabled:
			_last_disabled = disabled
			queue_redraw()

	func _scale_to(target: float) -> void:
		if not is_inside_tree() or disabled:
			return
		pivot_offset = size * 0.5
		if _scale_tw and _scale_tw.is_valid():
			_scale_tw.kill()
		_scale_tw = create_tween()
		_scale_tw.tween_property(self, "scale", Vector2(target, target), 0.11).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		if icon_kind.is_empty():
			return
		var col: Color
		if disabled:
			col = Color(0.72, 0.72, 0.76, 0.42)
		elif _hover:
			col = Color(1.0, 0.98, 0.92, 0.98)
		else:
			col = get_theme_color("font_color")
		var cx := 22.0
		var cy := size.y * 0.5
		match icon_kind:
			"hint":
				var pts := PackedVector2Array([
					Vector2(cx, cy - 6.5), Vector2(cx + 2.1, cy - 2.1), Vector2(cx + 6.5, cy),
					Vector2(cx + 2.1, cy + 2.1), Vector2(cx, cy + 6.5), Vector2(cx - 2.1, cy + 2.1),
					Vector2(cx - 6.5, cy), Vector2(cx - 2.1, cy - 2.1),
				])
				draw_colored_polygon(pts, col)
				draw_circle(Vector2(cx + 6.4, cy - 5.2), 1.4, Color(col.r, col.g, col.b, 0.78))
			"reset", "replay":
				draw_arc(Vector2(cx, cy), 5.2, -0.55 * PI, 1.25 * PI, 18, col, 1.7, true)
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx - 6.4, cy - 5.8), Vector2(cx - 1.0, cy - 5.6), Vector2(cx - 5.0, cy - 1.6),
				]), col)
			"check":
				draw_polyline(PackedVector2Array([
					Vector2(cx - 5.6, cy + 0.4), Vector2(cx - 1.6, cy + 4.2), Vector2(cx + 6.0, cy - 4.2),
				]), col, 2.1, true)
			"close":
				draw_line(Vector2(cx - 4.2, cy - 4.2), Vector2(cx + 4.2, cy + 4.2), col, 1.9, true)
				draw_line(Vector2(cx + 4.2, cy - 4.2), Vector2(cx - 4.2, cy + 4.2), col, 1.9, true)


class _Badge extends Control:
	var text := ""
	var font: Font
	var accent := Color(1.0, 0.85, 0.50)
	var fill := Color(0.05, 0.03, 0.02, 0.72)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if text.is_empty():
			return
		var f := font if font else get_theme_default_font()
		var tw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var pill_w := tw + 52.0
		var rect := Rect2((size.x - pill_w) * 0.5, 0.0, pill_w, size.y)
		var sb := StyleBoxFlat.new()
		sb.bg_color = fill
		sb.border_color = Color(accent.r, accent.g, accent.b, 0.58)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(int(size.y * 0.5))
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 2)
		draw_style_box(sb, rect)
		# Hoa văn kim cương hai bên
		var sides: Array[float] = [-1.0, 1.0]
		for side in sides:
			var dx: float = rect.position.x + 14.0 if side < 0.0 else rect.end.x - 14.0
			var dy: float = size.y * 0.5
			draw_colored_polygon(PackedVector2Array([
				Vector2(dx, dy - 3.2), Vector2(dx + 3.2, dy), Vector2(dx, dy + 3.2), Vector2(dx - 3.2, dy),
			]), Color(accent.r, accent.g, accent.b, 0.88))
		draw_string(f, Vector2(rect.position.x, size.y * 0.5 + 3.6), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color(accent.r * 0.4 + 0.6, accent.g * 0.4 + 0.6, accent.b * 0.4 + 0.6, 0.96))


class _OrnamentDivider extends Control:
	var color := Color(0.95, 0.82, 0.56, 0.55)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var cy := size.y * 0.5
		var cx := size.x * 0.5
		var half := size.x * 0.5
		var sides: Array[float] = [-1.0, 1.0]
		for side in sides:
			var x0 := cx + side * 17.0
			var x1 := cx + side * half
			var segs := 16
			for i in range(segs):
				var t0 := float(i) / float(segs)
				var t1 := float(i + 1) / float(segs)
				var a := color.a * (1.0 - t0 * 0.92)
				draw_line(
					Vector2(lerpf(x0, x1, t0), cy),
					Vector2(lerpf(x0, x1, t1), cy),
					Color(color.r, color.g, color.b, a), 1.4, true
				)
			var dot_x := cx + side * 11.5
			draw_circle(Vector2(dot_x, cy), 1.8, Color(color.r, color.g, color.b, color.a * 0.85))
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx, cy - 5.4), Vector2(cx + 5.4, cy), Vector2(cx, cy + 5.4), Vector2(cx - 5.4, cy),
		]), color)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx, cy - 2.4), Vector2(cx + 2.4, cy), Vector2(cx, cy + 2.4), Vector2(cx - 2.4, cy),
		]), Color(1.0, 0.97, 0.90, 0.72))


class _SoftGlow extends Control:
	var color := Color(1.0, 0.85, 0.5, 0.5)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var maxr := minf(size.x, size.y) * 0.5
		for i in range(14):
			var t := float(i) / 14.0
			var r := maxr * (1.0 - t)
			var a := color.a * (0.02 + 0.16 * t * t)
			draw_circle(c, r, Color(color.r, color.g, color.b, a))


class _PanelPlate extends Control:
	var bg_color := Color(0.03, 0.02, 0.01, 0.34)
	var border_color := Color(1.0, 0.85, 0.55, 0.20)
	var corner := 18
	var _sb: StyleBoxFlat

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if _sb == null:
			_sb = StyleBoxFlat.new()
			_sb.bg_color = bg_color
			_sb.border_color = border_color
			_sb.set_border_width_all(1)
			_sb.set_corner_radius_all(corner)
			_sb.shadow_color = Color(0, 0, 0, 0.32)
			_sb.shadow_size = 10
			_sb.shadow_offset = Vector2(0, 4)
		draw_style_box(_sb, Rect2(Vector2.ZERO, size))
		# Viền trong mờ tạo chiều sâu
		var inner := Rect2(5.0, 5.0, size.x - 10.0, size.y - 10.0)
		var isb := StyleBoxFlat.new()
		isb.bg_color = Color(0, 0, 0, 0)
		isb.border_color = Color(border_color.r, border_color.g, border_color.b, border_color.a * 0.55)
		isb.set_border_width_all(1)
		isb.set_corner_radius_all(maxi(4, corner - 5))
		draw_style_box(isb, inner)
		draw_line(Vector2(corner, 3.0), Vector2(size.x - corner, 3.0), Color(1.0, 1.0, 1.0, 0.07), 1.0, true)


class _SoftShadow extends Control:
	var radius := 14
	var strength := 0.42
	var _sb: StyleBoxFlat

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if _sb == null:
			_sb = StyleBoxFlat.new()
			_sb.bg_color = Color(0, 0, 0, 0)
			_sb.set_corner_radius_all(radius)
			_sb.shadow_color = Color(0, 0, 0, strength)
			_sb.shadow_size = 16
			_sb.shadow_offset = Vector2(0, 6)
		draw_style_box(_sb, Rect2(Vector2.ZERO, size))


class _SlotNumber extends Control:
	var number := 1
	var font: Font
	var accent := Color(0.95, 0.82, 0.56, 0.85)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(c.x, c.y) - 0.5
		draw_circle(c + Vector2(0, 1.4), r, Color(0, 0, 0, 0.36))
		draw_circle(c, r, Color(0.055, 0.042, 0.03, 0.82))
		draw_arc(c, r, 0.0, TAU, 24, Color(accent.r, accent.g, accent.b, 0.52), 1.1, true)
		var f := font if font else get_theme_default_font()
		draw_string(f, Vector2(0.0, c.y + 3.8), str(number), HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, Color(accent.r, accent.g, accent.b, 0.95))


class _FeedbackIcon extends Control:
	var kind := "info"
	var color := Color(1.0, 0.9, 0.7)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		if kind == "info":
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -6.2), c + Vector2(5.0, 0), c + Vector2(0, 6.2), c + Vector2(-5.0, 0),
			]), color)
			draw_circle(c, 1.7, Color(0.05, 0.03, 0.02, 0.85))
		elif kind == "error":
			draw_circle(c, 8.2, Color(color.r, color.g, color.b, 0.20))
			draw_arc(c, 8.2, 0.0, TAU, 24, color, 1.6, true)
			draw_line(c + Vector2(0.0, -4.4), c + Vector2(0.0, 1.0), color, 2.0, true)
			draw_circle(c + Vector2(0.0, 4.2), 1.3, color)
		else:
			draw_circle(c, 8.2, Color(color.r, color.g, color.b, 0.20))
			draw_arc(c, 8.2, 0.0, TAU, 24, color, 1.6, true)
			draw_polyline(PackedVector2Array([
				c + Vector2(-3.7, 0.2), c + Vector2(-0.9, 3.0), c + Vector2(4.0, -3.0),
			]), color, 2.0, true)


class _Vignette extends Control:
	var tint := Color(0.02, 0.015, 0.01, 1.0)
	var accent := Color(1.0, 0.9, 0.6, 0.4)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var band := 150.0
		var steps := 26
		for i in range(steps):
			var t := float(i) / float(steps)
			var a := (1.0 - t) * (1.0 - t) * 0.66
			var step_h := band / float(steps) + 1.0
			draw_rect(Rect2(0.0, t * band, w, step_h), Color(tint.r, tint.g, tint.b, a), true)
			draw_rect(Rect2(0.0, h - t * band - step_h, w, step_h), Color(tint.r, tint.g, tint.b, a * 0.94), true)
		var side_band := 90.0
		var ssteps := 14
		for i in range(ssteps):
			var t2 := float(i) / float(ssteps)
			var a2 := (1.0 - t2) * (1.0 - t2) * 0.40
			var step_w := side_band / float(ssteps) + 1.0
			draw_rect(Rect2(t2 * side_band, 0.0, step_w, h), Color(tint.r, tint.g, tint.b, a2), true)
			draw_rect(Rect2(w - t2 * side_band - step_w, 0.0, step_w, h), Color(tint.r, tint.g, tint.b, a2), true)
		# Đường viền mảnh trong suốt tạo khung
		var frame := Rect2(13.0, 13.0, w - 26.0, h - 26.0)
		draw_rect(frame, Color(accent.r, accent.g, accent.b, 0.10), false, 1.0)
		draw_rect(Rect2(17.0, 17.0, w - 34.0, h - 34.0), Color(accent.r, accent.g, accent.b, 0.045), false, 1.0)


var _active := false
var _finished := false
var _config: Dictionary = {}
var _kind := ""
var _theme_id := "stone"
var _tile_kind := "word"
var _palette: Dictionary = {}
var _run_id := 0
var _shaking := false
var _wrong_count := 0
var _hands_tw: Tween

# Fonts & textures cached once
var _f_serif_bold: Font
var _f_serif_med: Font
var _f_serif_italic: Font
var _f_sans: Font
var _f_sans_bold: Font
var _f_horror: FontVariation
var _bg_textures: Dictionary = {}
var _jar_textures: Dictionary = {}
var _rune_textures: Dictionary = {}
var _sigil_textures: Dictionary = {}
var _paper_note_tex: Texture2D
var _paper_scrap_tex: Texture2D
var _stone_dial_tex: Texture2D

# Root scene nodes
var _root: ColorRect
var _bg_rect: TextureRect
var _wash_rect: ColorRect
var _vignette: _Vignette
var _ambient: _AmbientFX
var _hand_left: TextureRect
var _hand_right: TextureRect
var _stage: Control
var _dynamic_nodes: Array[Node] = []
var _feedback_panel: Panel
var _feedback_label: Label
var _feedback_icon: _FeedbackIcon
var _feedback_state := "info"
var _feedback_last_text := ""
var _feedback_tw: Tween
var _btn_row: HBoxContainer
var _hint_btn: Button
var _reset_btn: Button
var _primary_btn: Button
var _close_btn: Button

# Order state
var _items: Array = []
var _solution: Array = []
var _slots: Array = []
var _tray: Array = []
var _slot_locked: Array = []
var _slot_buttons: Array = []
var _tray_buttons: Dictionary = {}
var _order_tray_positions: Dictionary = {}
var _order_status_label: Label
var _slots_caption := ""
var _selected_item := -1
var _selected_source := ""
var _selected_slot := -1

# Hints
var _hints: Array[String] = []
var _hint_index := 0

# Lock state
var _lock_symbols: Array = []
var _lock_solution: Array = []
var _lock_current: Array = []
var _lock_dials: Array = []
var _lock_names: Array = []
var _lock_show_names := true

# Sequence state
var _seq_symbols: Array = []
var _seq_solution: Array = []
var _seq_buttons: Array = []
var _seq_orbs: _ProgressOrbs
var _seq_input_index := 0
var _seq_accepting := false
var _seq_flash_time := 0.56
var _seq_gap_time := 0.24


func _ready() -> void:
	layer = 46
	process_mode = Node.PROCESS_MODE_ALWAYS
	_preload_assets()
	_palette = _make_palette("stone")
	_build_base()
	visible = false


func _preload_assets() -> void:
	_f_serif_bold = _safe_load_font(FONT_SERIF_BOLD)
	_f_serif_med = _safe_load_font(FONT_SERIF_MED)
	_f_serif_italic = _safe_load_font(FONT_SERIF_ITALIC)
	_f_sans = _safe_load_font(FONT_SANS)
	_f_sans_bold = _safe_load_font(FONT_SANS_BOLD)
	var horror_base := _safe_load_font(FONT_HORROR)
	if horror_base:
		_f_horror = FontVariation.new()
		_f_horror.base_font = horror_base
		_f_horror.spacing_glyph = 2
		_f_horror.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.10, 1.0), Vector2.ZERO)

	for t in ["kitchen", "paper", "stone", "nightmare"]:
		_bg_textures[t] = _safe_load_tex(ASSET_DIR + "bg_%s.png" % t)
	for j in ["nuoc_mam", "muoi", "duong", "mi_chinh", "ot_bot"]:
		_jar_textures[j] = _safe_load_tex(ASSET_DIR + "jar_%s.png" % j)
	for r in ["moon", "mist", "flame", "water", "eye", "leaf"]:
		_rune_textures[r] = _safe_load_tex(ASSET_DIR + "rune_%s.png" % r)
	for s in ["mieng", "mat", "tay", "chan"]:
		_sigil_textures[s] = _safe_load_tex(ASSET_DIR + "sigil_%s.png" % s)
	_paper_note_tex = _safe_load_tex(ASSET_DIR + "paper_note.png")
	_paper_scrap_tex = _safe_load_tex(ASSET_DIR + "paper_scrap.png")
	_stone_dial_tex = _safe_load_tex(ASSET_DIR + "stone_dial.png")


func is_open() -> bool:
	return _active


func open(cfg: Dictionary) -> void:
	_run_id += 1
	_config = cfg
	_kind = String(cfg.get("kind", "order"))
	_tile_kind = String(cfg.get("tile_style", "word"))
	_theme_id = _resolve_theme(cfg)
	_palette = _make_palette(_theme_id)
	_finished = false
	_active = true
	_selected_item = -1
	_selected_source = ""
	_selected_slot = -1
	_seq_accepting = false
	_seq_input_index = 0
	_wrong_count = 0
	_order_status_label = null
	_seq_orbs = null
	_hints.clear()
	for h in cfg.get("hints", []):
		_hints.append(String(h))
	_hint_index = 0
	_clear_dynamic()
	_apply_theme()

	_feedback_state = "info"
	_raw_feedback("", _palette["feedback_info"])
	_hint_btn.visible = false
	_hint_btn.disabled = false
	_hint_btn.text = "Gợi ý"
	_reset_btn.visible = false
	_reset_btn.disabled = false
	_primary_btn.visible = false
	_primary_btn.disabled = false
	_primary_btn.text = "Kiểm tra"
	_close_btn.disabled = false
	_close_btn.visible = bool(cfg.get("can_close", true))

	match _theme_id:
		"kitchen":
			_build_kitchen(cfg)
		"paper":
			_build_paper(cfg)
		"stone":
			_build_stone(cfg)
		"nightmare":
			_build_nightmare(cfg)
		_:
			if _kind == "lock":
				_build_stone(cfg)
			elif _kind == "sequence":
				_build_nightmare(cfg)
			elif _tile_kind == "jar":
				_build_kitchen(cfg)
			else:
				_build_paper(cfg)

	_root.modulate.a = 0.0
	visible = true
	var open_run := _run_id
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not is_inside_tree() or not _active or open_run != _run_id:
		return


func _resolve_theme(cfg: Dictionary) -> String:
	if cfg.has("theme"):
		return String(cfg["theme"])
	match _kind:
		"lock":
			return "stone"
		"sequence":
			return "nightmare"
		_:
			return "kitchen" if _tile_kind == "jar" else "paper"


func _build_base() -> void:
	_root = ColorRect.new()
	_root.color = Color(0.02, 0.015, 0.018, 1.0)
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_bg_rect)

	_wash_rect = ColorRect.new()
	_wash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_wash_rect)

	_vignette = _Vignette.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_vignette)

	_ambient = _AmbientFX.new()
	_ambient.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_ambient)

	_hand_left = _make_corner_hand(false)
	_hand_right = _make_corner_hand(true)
	_root.add_child(_hand_left)
	_root.add_child(_hand_right)

	# Sân khấu 1152x648 căn giữa để mọi đạo cụ khớp chính xác lên hình nền vẽ tay
	_stage = Control.new()
	_stage.anchor_left = 0.5
	_stage.anchor_right = 0.5
	_stage.anchor_top = 0.5
	_stage.anchor_bottom = 0.5
	_stage.offset_left = -STAGE_SIZE.x * 0.5
	_stage.offset_right = STAGE_SIZE.x * 0.5
	_stage.offset_top = -STAGE_SIZE.y * 0.5
	_stage.offset_bottom = STAGE_SIZE.y * 0.5
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_stage)

	_feedback_panel = Panel.new()
	_feedback_panel.position = Vector2(116.0, 540.0)
	_feedback_panel.size = Vector2(920.0, 38.0)
	_feedback_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_feedback_panel.add_theme_stylebox_override("panel", _make_feedback_style("info"))
	_stage.add_child(_feedback_panel)

	_feedback_icon = _FeedbackIcon.new()
	_feedback_icon.anchor_left = 0.0
	_feedback_icon.anchor_right = 0.0
	_feedback_icon.anchor_top = 0.5
	_feedback_icon.anchor_bottom = 0.5
	_feedback_icon.offset_left = 18.0
	_feedback_icon.offset_right = 36.0
	_feedback_icon.offset_top = -9.0
	_feedback_icon.offset_bottom = 9.0
	_feedback_panel.add_child(_feedback_icon)

	_feedback_label = Label.new()
	_feedback_label.anchor_left = 0.0
	_feedback_label.anchor_top = 0.0
	_feedback_label.anchor_right = 1.0
	_feedback_label.anchor_bottom = 1.0
	_feedback_label.offset_left = 44.0
	_feedback_label.offset_right = -44.0
	_feedback_label.offset_top = 2.0
	_feedback_label.offset_bottom = -2.0
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _f_sans:
		_feedback_label.add_theme_font_override("font", _f_sans)
	_feedback_label.add_theme_font_size_override("font_size", 14)
	_feedback_label.add_theme_constant_override("line_spacing", -1)
	_feedback_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	_feedback_label.add_theme_constant_override("outline_size", 2)
	_feedback_panel.add_child(_feedback_label)

	_btn_row = HBoxContainer.new()
	_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_btn_row.add_theme_constant_override("separation", 14)
	_btn_row.position = Vector2(176.0, 590.0)
	_btn_row.size = Vector2(800.0, 40.0)
	_stage.add_child(_btn_row)

	_hint_btn = _make_pill_button("Gợi ý", false, 150.0, "hint")
	_hint_btn.pressed.connect(_on_hint_pressed)
	_btn_row.add_child(_hint_btn)

	_reset_btn = _make_pill_button("Xếp lại", false, 124.0, "reset")
	_reset_btn.pressed.connect(_on_reset_order_pressed)
	_btn_row.add_child(_reset_btn)

	_primary_btn = _make_pill_button("Kiểm tra", true, 186.0, "check")
	_primary_btn.pressed.connect(_on_primary_pressed)
	_btn_row.add_child(_primary_btn)

	_close_btn = _make_pill_button("Đóng [Esc]", false, 142.0, "close")
	_close_btn.pressed.connect(_on_close_pressed)
	_btn_row.add_child(_close_btn)


func _make_corner_hand(right_side: bool) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = _safe_load_tex(HAND_GRAB_PATH if right_side else HAND_REACH_PATH)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.flip_h = right_side
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.modulate = Color(0.75, 0.72, 0.85, 0.36)
	tr.anchor_top = 0.5
	tr.anchor_bottom = 0.5
	if right_side:
		tr.anchor_left = 1.0
		tr.anchor_right = 1.0
		tr.offset_left = -200.0
		tr.offset_right = 40.0
		tr.offset_top = 18.0
		tr.offset_bottom = 124.0
	else:
		tr.anchor_left = 0.0
		tr.anchor_right = 0.0
		tr.offset_left = -40.0
		tr.offset_right = 200.0
		tr.offset_top = -124.0
		tr.offset_bottom = -18.0
	tr.visible = false
	return tr


func _make_feedback_style(state: String) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	var accent: Color = _palette["accent"]
	var bg := Color(0.035, 0.028, 0.028, 0.80)
	var bd := Color(accent.r, accent.g, accent.b, 0.42)
	if state == "error":
		bg = Color(0.15, 0.022, 0.028, 0.92)
		bd = Color(1.0, 0.36, 0.32, 0.88)
	elif state == "success":
		bg = Color(0.055, 0.125, 0.075, 0.90)
		var okc: Color = _palette["feedback_ok"]
		bd = Color(okc.r, okc.g, okc.b, 0.80)
	sb.bg_color = bg
	sb.border_color = bd
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(19)
	sb.shadow_color = Color(0, 0, 0, 0.42)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 3)
	return sb


func _apply_theme() -> void:
	_bg_rect.texture = _bg_textures.get(_theme_id, null) as Texture2D
	_wash_rect.color = _palette["wash"]
	if _vignette:
		_vignette.tint = _palette["vignette"]
		_vignette.accent = _palette["accent"]
		_vignette.queue_redraw()
	_ambient.particle_color = _palette["particle"]
	_ambient.eye_color = _palette.get("eyes", Color(0.86, 0.84, 0.62))
	_ambient.reset_mood()
	_reset_hands()
	_style_pill_button(_hint_btn, false)
	_style_pill_button(_reset_btn, false)
	_style_pill_button(_primary_btn, true)
	_style_pill_button(_close_btn, false)


func _make_pill_button(txt: String, primary: bool, min_w: float, icon_kind: String = "") -> Button:
	var btn := _PillButton.new()
	btn.icon_kind = icon_kind
	btn.text = txt
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(min_w, 38.0)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if _f_sans_bold:
		btn.add_theme_font_override("font", _f_sans_bold)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	btn.add_theme_constant_override("shadow_offset_x", 0)
	btn.add_theme_constant_override("shadow_offset_y", 1)
	_style_pill_button(btn, primary)
	return btn


func _style_pill_button(btn: Button, primary: bool) -> void:
	if btn == null:
		return
	var accent: Color = _palette["accent"]
	var normal := StyleBoxFlat.new()
	normal.bg_color = _palette["primary_bg"] if primary else _palette["btn_bg"]
	normal.border_color = _palette["primary_border"] if primary else _palette["btn_border"]
	normal.set_border_width_all(2 if primary else 1)
	normal.set_corner_radius_all(20)
	normal.content_margin_left = 38
	normal.content_margin_right = 18
	normal.content_margin_top = 5
	normal.content_margin_bottom = 5
	normal.shadow_color = Color(0, 0, 0, 0.46)
	normal.shadow_size = 7 if primary else 4
	normal.shadow_offset = Vector2(0, 3)
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = _palette["primary_hover"] if primary else _palette["btn_hover"]
	hover.border_color = _palette["primary_border"] if primary else Color(accent.r, accent.g, accent.b, 0.86)
	hover.set_border_width_all(2)
	hover.shadow_color = Color(0, 0, 0, 0.52)
	hover.shadow_size = 10 if primary else 7
	hover.shadow_offset = Vector2(0, 4)
	var pressed: StyleBoxFlat = hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(hover.bg_color.r * 0.84, hover.bg_color.g * 0.84, hover.bg_color.b * 0.84, hover.bg_color.a)
	pressed.shadow_size = 4
	pressed.shadow_offset = Vector2(0, 2)
	var disabled: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.05, 0.05, 0.06, 0.56)
	disabled.border_color = Color(0.42, 0.42, 0.46, 0.36)
	disabled.shadow_size = 0
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", _palette["primary_text"] if primary else _palette["btn_text"])
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.92))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.98, 0.92))
	btn.add_theme_color_override("font_disabled_color", Color(0.66, 0.66, 0.70, 0.50))


func _make_stage_label(text: String, pos: Vector2, sz: Vector2, font: Font, font_sz: int, col: Color, outline: int = 3) -> Label:
	var lbl := Label.new()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if font:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	if outline > 0:
		lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.01, 0.01, 0.88))
		lbl.add_theme_constant_override("outline_size", outline)
		lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 2)
	# Set text after autowrap/fonts so minimum width stays 0 and wrapping works.
	lbl.text = text
	lbl.position = pos
	lbl.size = sz
	_add_dyn(lbl)
	return lbl


func _make_title(text: String, pos: Vector2, sz: Vector2, font_sz: int, col: Color) -> Label:
	var title_font: Font = _f_horror if _f_horror else _f_serif_bold
	var lbl := _make_stage_label(text, pos, sz, title_font, font_sz, col, 5)
	lbl.add_theme_color_override("font_outline_color", Color(0.025, 0.012, 0.01, 0.92))
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.72))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 3)
	return lbl


func _make_badge(text: String, y: float, width: float = 600.0) -> void:
	if text.strip_edges().is_empty():
		return
	var b := _Badge.new()
	b.text = text
	b.font = _f_sans_bold
	b.accent = _palette["accent"]
	b.fill = _palette["plate_bg"]
	b.position = Vector2((STAGE_SIZE.x - width) * 0.5, y)
	b.size = Vector2(width, 18.0)
	_add_dyn(b)


func _make_divider(y: float, width: float = 360.0, alpha: float = 0.58) -> void:
	var d := _OrnamentDivider.new()
	var ac: Color = _palette["accent"]
	d.color = Color(ac.r, ac.g, ac.b, alpha)
	d.position = Vector2((STAGE_SIZE.x - width) * 0.5, y)
	d.size = Vector2(width, 12.0)
	_add_dyn(d)


func _make_soft_glow(center: Vector2, size_v: Vector2, color: Color) -> void:
	var g := _SoftGlow.new()
	g.color = color
	g.position = center - size_v * 0.5
	g.size = size_v
	_add_dyn(g)


func _make_plate(pos: Vector2, sz: Vector2, corner: int = 18) -> void:
	var p := _PanelPlate.new()
	var bg: Color = _palette["plate_bg"]
	var bd: Color = _palette["plate_border"]
	p.bg_color = bg
	p.border_color = bd
	p.corner = corner
	p.position = pos
	p.size = sz
	_add_dyn(p)


func _make_chip_label(text: String, pos: Vector2, sz: Vector2, font: Font, font_sz: int, col: Color) -> Label:
	var lbl := _make_stage_label(text, pos, sz, font, font_sz, col, 2)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bg: Color = _palette["plate_bg"]
	var bd: Color = _palette["plate_border"]
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(bg.r, bg.g, bg.b, minf(0.86, bg.a + 0.40))
	sb.border_color = Color(bd.r, bd.g, bd.b, minf(0.85, bd.a + 0.24))
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(int(sz.y * 0.5))
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	sb.shadow_color = Color(0, 0, 0, 0.30)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	lbl.add_theme_stylebox_override("normal", sb)
	return lbl


func _add_dyn(n: Node) -> void:
	_stage.add_child(n)
	_dynamic_nodes.append(n)


func _clear_dynamic() -> void:
	for n in _dynamic_nodes:
		if is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.queue_free()
	_dynamic_nodes.clear()
	_order_status_label = null
	_slot_buttons.clear()
	_tray_buttons.clear()
	_order_tray_positions.clear()
	_lock_dials.clear()
	_lock_names.clear()
	_seq_buttons.clear()


func _raw_feedback(txt: String, col: Color) -> void:
	if _feedback_label == null:
		return
	_feedback_label.text = txt
	_feedback_label.add_theme_color_override("font_color", col)
	var state := "info"
	var icon_col: Color = _palette["accent"]
	if _feedback_state == "error":
		state = "error"
		icon_col = _palette["feedback_error"]
	elif _feedback_state == "success":
		state = "success"
		icon_col = _palette["feedback_ok"]
	if _feedback_icon:
		_feedback_icon.kind = state
		_feedback_icon.color = icon_col
		_feedback_icon.queue_redraw()
	if _feedback_panel != null:
		_feedback_panel.add_theme_stylebox_override("panel", _make_feedback_style(state))
		var show := not txt.is_empty()
		_feedback_panel.visible = show
		if show and txt != _feedback_last_text:
			if _feedback_tw and _feedback_tw.is_valid():
				_feedback_tw.kill()
			_feedback_panel.modulate.a = 0.0
			_feedback_tw = create_tween()
			_feedback_tw.tween_property(_feedback_panel, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		elif show:
			_feedback_panel.modulate.a = 1.0
		_feedback_last_text = txt


func _set_feedback(txt: String, is_error: bool, is_success: bool = false) -> void:
	var col: Color = _palette["feedback_info"]
	_feedback_state = "info"
	if is_error:
		col = _palette["feedback_error"]
		_feedback_state = "error"
	elif is_success:
		col = _palette["feedback_ok"]
		_feedback_state = "success"
	_raw_feedback(txt, col)


func _shake_stage() -> void:
	_wrong_count += 1
	if _ambient:
		_ambient.error_flash = 1.0
		_ambient.dread = minf(1.0, 0.62 + 0.13 * float(_wrong_count - 1))
	_lunge_hands()
	if _shaking:
		return
	_shaking = true
	var base := _stage.position
	var strength := 8.0 + minf(7.0, float(_wrong_count - 1) * 2.2)
	for i in range(8):
		if not is_inside_tree() or not _active:
			_shaking = false
			return
		var amp := strength * (1.0 - float(i) / 8.0)
		var off := Vector2(randf_range(-amp, amp), randf_range(-amp * 0.25, amp * 0.25))
		if i % 2 == 1:
			off.x = -off.x
		_stage.position = base + off
		await get_tree().create_timer(0.025).timeout
	if is_inside_tree():
		_stage.position = base
	_shaking = false


func _reset_hands() -> void:
	if _hands_tw and _hands_tw.is_valid():
		_hands_tw.kill()
	_hands_tw = null
	if not _hand_left or not _hand_right:
		return
	var is_night := _theme_id == "nightmare"
	_hand_left.offset_left = -40.0
	_hand_left.offset_right = 200.0
	_hand_right.offset_left = -200.0
	_hand_right.offset_right = 40.0
	_hand_left.visible = is_night
	_hand_right.visible = is_night
	_hand_left.modulate = Color(0.75, 0.72, 0.85, 0.36)
	_hand_right.modulate = Color(0.75, 0.72, 0.85, 0.36)

func _lunge_hands() -> void:
	if not _hand_left or not _hand_right:
		return
	var is_night := _theme_id == "nightmare"
	if _hands_tw and _hands_tw.is_valid():
		_hands_tw.kill()
	_hand_left.visible = true
	_hand_right.visible = true
	if is_night:
		var la := maxf(0.0, _hand_left.modulate.a)
		var ra := maxf(0.0, _hand_right.modulate.a)
		_hand_left.modulate = Color(0.75, 0.72, 0.85, la)
		_hand_right.modulate = Color(0.75, 0.72, 0.85, ra)
	else:
		# Bàn tay nhợt nhạt, vấy sẫm đỏ vươn vào từ rìa màn hình mỗi khi giải sai
		_hand_left.modulate = Color(0.84, 0.66, 0.74, 0.0)
		_hand_right.modulate = Color(0.84, 0.66, 0.74, 0.0)
	var peak := 0.80 if is_night else 0.62
	_hands_tw = create_tween().set_parallel(true)
	_hands_tw.tween_property(_hand_left, "offset_left", 6.0, 0.12)
	_hands_tw.tween_property(_hand_left, "offset_right", 246.0, 0.12)
	_hands_tw.tween_property(_hand_right, "offset_left", -246.0, 0.12)
	_hands_tw.tween_property(_hand_right, "offset_right", -6.0, 0.12)
	_hands_tw.tween_property(_hand_left, "modulate:a", peak, 0.12)
	_hands_tw.tween_property(_hand_right, "modulate:a", peak, 0.12)
	_hands_tw.tween_callback(_retreat_hands).set_delay(0.22)

func _retreat_hands() -> void:
	if not _hand_left or not _hand_right:
		return
	var base_alpha := 0.36 if _theme_id == "nightmare" else 0.0
	_hands_tw = create_tween().set_parallel(true)
	_hands_tw.tween_property(_hand_left, "offset_left", -40.0, 0.46)
	_hands_tw.tween_property(_hand_left, "offset_right", 200.0, 0.46)
	_hands_tw.tween_property(_hand_right, "offset_left", -200.0, 0.46)
	_hands_tw.tween_property(_hand_right, "offset_right", 40.0, 0.46)
	_hands_tw.tween_property(_hand_left, "modulate:a", base_alpha, 0.46)
	_hands_tw.tween_property(_hand_right, "modulate:a", base_alpha, 0.46)
	_hands_tw.tween_callback(_finish_hands_retreat).set_delay(0.48)

func _finish_hands_retreat() -> void:
	if _theme_id == "nightmare":
		return
	if _hand_left and _hand_right:
		_hand_left.visible = false
		_hand_right.visible = false


func _finish_solved() -> void:
	if _finished:
		return
	_finished = true
	_seq_accepting = false
	_hint_btn.disabled = true
	_reset_btn.disabled = true
	_primary_btn.disabled = true
	_close_btn.disabled = true
	_set_feedback(String(_config.get("success_text", "Chính xác!")), false, true)
	if _ambient:
		_ambient.success_flash = 1.0
		_ambient.spawn_success_burst(Vector2(0.5, 0.42), _palette["accent"])
	var my_run := _run_id
	await get_tree().create_timer(1.05).timeout
	if not is_inside_tree() or my_run != _run_id:
		return
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 0.0, 0.22)
	await tw.finished
	if not is_inside_tree() or my_run != _run_id:
		return
	_active = false
	visible = false
	solved.emit()


func _on_close_pressed() -> void:
	if _finished or not _active:
		return
	if not bool(_config.get("can_close", true)):
		return
	_active = false
	_seq_accepting = false
	_run_id += 1
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not _active or _finished:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE and bool(_config.get("can_close", true)):
			get_viewport().set_input_as_handled()
			_on_close_pressed()


func _on_primary_pressed() -> void:
	if not _active or _finished:
		return
	match _kind:
		"order":
			if not _all_slots_filled():
				_set_feedback(String(_config.get("incomplete_text", "Hãy đặt hết các mảnh vào ô trước đã.")), true)
				_shake_stage()
			elif _order_is_correct():
				_finish_solved()
			else:
				_set_feedback(String(_config.get("wrong_text", "Chưa đúng thứ tự… Hãy đọc lại gợi ý rồi thử lại.")), true)
				_shake_stage()
		"lock":
			_submit_lock()


func _on_hint_pressed() -> void:
	if not _active or _finished:
		return
	if _kind == "sequence":
		_start_sequence_playback()
	else:
		_show_next_hint()


func _show_next_hint() -> void:
	if _hints.is_empty():
		return
	if _hint_index >= _hints.size():
		_hint_btn.disabled = true
		return
	_set_feedback("Gợi ý: " + _hints[_hint_index], false, true)
	_hint_index += 1
	if _hint_index >= _hints.size():
		_hint_btn.disabled = true
		_hint_btn.text = "Hết gợi ý"
	else:
		_hint_btn.text = "Gợi ý (%d/%d)" % [_hint_index, _hints.size()]


func _jar_texture_for(label: String) -> Texture2D:
	var low := label.to_lower()
	if low.find("mắm") >= 0:
		return _jar_textures.get("nuoc_mam", null) as Texture2D
	if low.find("muối") >= 0:
		return _jar_textures.get("muoi", null) as Texture2D
	if low.find("đường") >= 0:
		return _jar_textures.get("duong", null) as Texture2D
	if low.find("mì") >= 0:
		return _jar_textures.get("mi_chinh", null) as Texture2D
	if low.find("ớt") >= 0:
		return _jar_textures.get("ot_bot", null) as Texture2D
	return _jar_textures.get("duong", null) as Texture2D


func _sigil_texture_for(label: String) -> Texture2D:
	var up := label.to_upper()
	if up.find("MIỆNG") >= 0 or up.find("MIENG") >= 0:
		return _sigil_textures.get("mieng", null) as Texture2D
	if up.find("MẮT") >= 0 or up.find("MAT") >= 0:
		return _sigil_textures.get("mat", null) as Texture2D
	if up.find("TAY") >= 0:
		return _sigil_textures.get("tay", null) as Texture2D
	if up.find("CHÂN") >= 0 or up.find("CHAN") >= 0:
		return _sigil_textures.get("chan", null) as Texture2D
	return null


func _make_empty_button_style(btn: Button) -> void:
	var e := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", e)
	btn.add_theme_stylebox_override("hover", e)
	btn.add_theme_stylebox_override("pressed", e)
	btn.add_theme_stylebox_override("focus", e)
	btn.add_theme_stylebox_override("disabled", e)


# ---------------------------------------------------------------------------
# 1. KITCHEN — Sắp lại kệ gia vị của mẹ
# ---------------------------------------------------------------------------

func _build_kitchen(cfg: Dictionary) -> void:
	_init_order_state(cfg)
	var title_col: Color = _palette["title"]
	var sub_col: Color = _palette["subtitle"]
	var clue_col: Color = _palette["clue"]

	_make_soft_glow(Vector2(576.0, 312.0), Vector2(860.0, 380.0), Color(1.0, 0.80, 0.44, 0.42))
	_make_badge(String(cfg.get("badge_text", "")), 1.0)
	_make_title(String(cfg.get("title", "Câu đố")), Vector2(176, 15), Vector2(800, 40), 30, title_col)
	_make_stage_label(String(cfg.get("subtitle", "")), Vector2(126, 53), Vector2(900, 18), _f_sans, 12, sub_col, 2)

	# Tờ giấy ghi chú ghim đinh đỏ căn giữa giữa hai chùm tỏi ớt khô
	var note_shadow := _SoftShadow.new()
	note_shadow.position = Vector2(229, 86)
	note_shadow.size = Vector2(700, 118)
	note_shadow.radius = 12
	note_shadow.strength = 0.46
	_add_dyn(note_shadow)

	var note_bg := TextureRect.new()
	note_bg.texture = _paper_note_tex
	note_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	note_bg.stretch_mode = TextureRect.STRETCH_SCALE
	note_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	note_bg.position = Vector2(226, 82)
	note_bg.size = Vector2(700, 118)
	note_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_dyn(note_bg)

	var pin := _PushPin.new()
	pin.position = Vector2(564, 70)
	pin.size = Vector2(24, 24)
	_add_dyn(pin)

	var clue_lbl := _make_stage_label(String(cfg.get("clue", "")), Vector2(256, 94), Vector2(640, 94), _f_serif_med, 14, clue_col, 0)
	clue_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clue_lbl.add_theme_constant_override("line_spacing", 0)

	# Kệ gỗ phía trên đặt 5 hũ gia vị
	var shelf_y := 366.0
	var n_slots := _slots.size()
	var slot_spacing := 142.0
	var start_x := STAGE_SIZE.x * 0.5 - float(n_slots - 1) * slot_spacing * 0.5
	var centers: Array[float] = []
	for i in range(n_slots):
		centers.append(start_x + float(i) * slot_spacing)

	var shelf := _WoodShelf.new()
	shelf.position = Vector2(204.0, shelf_y)
	shelf.size = Vector2(744.0, 34.0)
	shelf.slot_centers_x = centers
	shelf.font = _f_sans_bold
	_add_dyn(shelf)

	var status := _make_chip_label("", Vector2(276, 202), Vector2(600, 24), _f_sans, 12, _palette["caption"])
	_order_status_label = status

	# Vùng bắt click nền dưới để trả hũ đang chọn về khay
	var tray_bg := Control.new()
	tray_bg.position = Vector2(150, 400)
	tray_bg.size = Vector2(852, 138)
	tray_bg.mouse_filter = Control.MOUSE_FILTER_PASS
	tray_bg.gui_input.connect(_on_tray_bg_input)
	_add_dyn(tray_bg)

	for i in range(n_slots):
		var b := _JarTile.new()
		b.position = Vector2(centers[i] - 60.0, shelf_y - 130.0)
		b.size = Vector2(120.0, 132.0)
		b.label_font = _f_sans_bold
		b.is_slot = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_make_empty_button_style(b)
		b.pressed.connect(_on_slot_pressed.bind(i))
		b.gui_input.connect(_on_slot_gui_input.bind(i))
		_add_dyn(b)
		_slot_buttons.append(b)

	# 5 hũ gia vị xáo trộn đứng ngay trên mặt tủ gỗ phía dưới
	var order: Array[int] = _shuffled_indices(_items.size())
	for pos in range(order.size()):
		var item_i := order[pos]
		var b := _JarTile.new()
		b.size = Vector2(118.0, 128.0)
		b.label_font = _f_sans_bold
		b.is_slot = false
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_make_empty_button_style(b)
		b.pressed.connect(_on_tray_pressed.bind(item_i))
		_add_dyn(b)
		_tray_buttons[item_i] = b

	_feedback_panel.position = Vector2(96.0, 542.0)
	_feedback_panel.size = Vector2(960.0, 38.0)
	_btn_row.position = Vector2(176.0, 588.0)
	_hint_btn.visible = not _hints.is_empty()
	_hint_btn.text = "Gợi ý (0/%d)" % _hints.size() if not _hints.is_empty() else "Gợi ý"
	_reset_btn.visible = true
	_primary_btn.visible = true
	_primary_btn.custom_minimum_size.x = 186.0
	_primary_btn.text = String(cfg.get("primary_text", "Kiểm tra"))
	_refresh_order()


# ---------------------------------------------------------------------------
# 2. PAPER — Mảnh giấy dưới nền nhà
# ---------------------------------------------------------------------------

func _build_paper(cfg: Dictionary) -> void:
	_init_order_state(cfg)
	var title_col: Color = _palette["title"]
	var sub_col: Color = _palette["subtitle"]
	var clue_col: Color = _palette["clue"]

	_make_soft_glow(Vector2(576.0, 384.0), Vector2(1000.0, 330.0), Color(1.0, 0.84, 0.55, 0.30))
	_make_badge(String(cfg.get("badge_text", "")), 2.0)
	_make_title(String(cfg.get("title", "Mảnh giấy")), Vector2(136, 18), Vector2(880, 40), 32, title_col)
	_make_stage_label(String(cfg.get("subtitle", "")), Vector2(116, 58), Vector2(920, 18), _f_sans, 12, sub_col, 2)
	var clue_lbl := _make_stage_label(String(cfg.get("clue", "")), Vector2(126, 79), Vector2(900, 42), _f_serif_italic, 14, clue_col, 2)
	clue_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clue_lbl.add_theme_constant_override("line_spacing", -1)

	_make_divider(122.0, 380.0, 0.55)

	var status := _make_chip_label("", Vector2(276, 134), Vector2(600, 24), _f_sans, 12, _palette["caption"])
	_order_status_label = status

	var n_slots := _slots.size()
	var slot_w := 108.0
	var slot_gap := 12.0
	var slot_accent: Color = _palette["accent"]
	if n_slots > 0:
		var total_w := float(n_slots) * slot_w + float(n_slots - 1) * slot_gap
		if total_w > 1020.0:
			slot_gap = 10.0
			slot_w = (1020.0 - float(n_slots - 1) * slot_gap) / float(n_slots)
		var sx0 := (STAGE_SIZE.x - (float(n_slots) * slot_w + float(n_slots - 1) * slot_gap)) * 0.5
		for i in range(n_slots):
			var bx := sx0 + float(i) * (slot_w + slot_gap)
			var b := _PaperTile.new()
			b.position = Vector2(bx, 170.0)
			b.size = Vector2(slot_w, 70.0)
			b.scrap_tex = _paper_scrap_tex
			b.word_font = _f_serif_bold
			b.item_seed = i
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			_make_empty_button_style(b)
			b.pressed.connect(_on_slot_pressed.bind(i))
			b.gui_input.connect(_on_slot_gui_input.bind(i))
			_add_dyn(b)
			_slot_buttons.append(b)
			var num := _SlotNumber.new()
			num.number = i + 1
			num.font = _f_sans_bold
			num.accent = Color(slot_accent.r, slot_accent.g, slot_accent.b, 0.85)
			num.position = Vector2(bx + slot_w * 0.5 - 10.0, 245.0)
			num.size = Vector2(20.0, 20.0)
			_add_dyn(num)

	_make_stage_label(String(cfg.get("tray_caption", "Chọn mảnh chữ rồi bấm vào ô để đặt — chuột phải để trả về bàn")), Vector2(126, 273), Vector2(900, 18), _f_sans, 12, _palette["caption"], 2)

	_make_plate(Vector2(132, 294), Vector2(888, 190), 18)

	# Vùng bắt click nền bàn gỗ để trả mảnh đang chọn về bàn
	var tray_bg := Control.new()
	tray_bg.position = Vector2(100, 294)
	tray_bg.size = Vector2(952, 190)
	tray_bg.mouse_filter = Control.MOUSE_FILTER_PASS
	tray_bg.gui_input.connect(_on_tray_bg_input)
	_add_dyn(tray_bg)

	var order: Array[int] = _shuffled_indices(_items.size())
	for item_i in order:
		var b := _PaperTile.new()
		b.size = Vector2(126.0, 70.0)
		b.scrap_tex = _paper_scrap_tex
		b.word_font = _f_serif_bold
		b.item_seed = item_i
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_make_empty_button_style(b)
		b.pressed.connect(_on_tray_pressed.bind(item_i))
		_add_dyn(b)
		_tray_buttons[item_i] = b

	_feedback_panel.position = Vector2(96.0, 520.0)
	_feedback_panel.size = Vector2(960.0, 40.0)
	_btn_row.position = Vector2(176.0, 576.0)
	_hint_btn.visible = not _hints.is_empty()
	_hint_btn.text = "Gợi ý (0/%d)" % _hints.size() if not _hints.is_empty() else "Gợi ý"
	_reset_btn.visible = true
	_primary_btn.visible = true
	_primary_btn.custom_minimum_size.x = 186.0
	_primary_btn.text = String(cfg.get("primary_text", "Ghép câu"))
	_refresh_order()


# ---------------------------------------------------------------------------
# 3. STONE — Phiến đá ngã ba
# ---------------------------------------------------------------------------

func _build_stone(cfg: Dictionary) -> void:
	_lock_symbols = cfg.get("symbols", [])
	_lock_solution = []
	for v in cfg.get("solution", []):
		_lock_solution.append(int(v))
	_lock_show_names = bool(cfg.get("show_names", true))
	_lock_current.clear()
	var n := _lock_solution.size()
	var sym_count := _lock_symbols.size()
	for i in range(n):
		var sol := int(_lock_solution[i])
		_lock_current.append((sol + 1 + i) % sym_count if sym_count > 1 else 0)

	var acc: Color = _palette["accent"]
	_make_soft_glow(Vector2(576.0, 352.0), Vector2(620.0, 310.0), Color(acc.r, acc.g, acc.b, 0.30))
	_make_badge(String(cfg.get("badge_text", "")), 92.0)
	_make_title(String(cfg.get("title", "Phiến đá")), Vector2(266, 108), Vector2(620, 38), 30, _palette["title"])
	_make_stage_label(String(cfg.get("subtitle", "")), Vector2(246, 146), Vector2(660, 18), _f_sans, 12, _palette["subtitle"], 2)
	var clue_lbl := _make_stage_label(String(cfg.get("clue", "")), Vector2(266, 166), Vector2(620, 72), _f_serif_italic, 14, _palette["clue"], 2)
	clue_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clue_lbl.add_theme_constant_override("line_spacing", -1)

	var dial_size := 128.0
	var spacing := 160.0
	var start_x := STAGE_SIZE.x * 0.5 - float(n - 1) * spacing * 0.5
	for i in range(n):
		var cx := start_x + float(i) * spacing
		var roman: String = ROMAN_NUMERALS[i] if i < ROMAN_NUMERALS.size() else str(i + 1)
		_make_stage_label(roman, Vector2(cx - 32.0, 244.0), Vector2(64.0, 20.0), _f_serif_bold, 14, Color(acc.r, acc.g, acc.b, 0.92), 2)

		var up := _ChevronButton.new()
		up.pointing_up = true
		up.accent = acc
		up.position = Vector2(cx - 23.0, 266.0)
		up.size = Vector2(46.0, 24.0)
		up.focus_mode = Control.FOCUS_NONE
		up.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_make_empty_button_style(up)
		up.pressed.connect(_on_wheel_step.bind(i, -1))
		_add_dyn(up)

		var dial := _StoneDial.new()
		dial.dial_tex = _stone_dial_tex
		dial.position = Vector2(cx - dial_size * 0.5, 292.0)
		dial.size = Vector2(dial_size, dial_size)
		dial.mouse_filter = Control.MOUSE_FILTER_STOP
		dial.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		dial.gui_input.connect(_on_wheel_icon_input.bind(i))
		_add_dyn(dial)
		_lock_dials.append(dial)

		var down := _ChevronButton.new()
		down.pointing_up = false
		down.accent = acc
		down.position = Vector2(cx - 23.0, 424.0)
		down.size = Vector2(46.0, 24.0)
		down.focus_mode = Control.FOCUS_NONE
		down.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_make_empty_button_style(down)
		down.pressed.connect(_on_wheel_step.bind(i, 1))
		_add_dyn(down)

		var name_lbl := _make_chip_label("", Vector2(cx - 80.0, 452.0), Vector2(160.0, 24.0), _f_sans_bold, 12, _palette["title"])
		name_lbl.visible = _lock_show_names
		_lock_names.append(name_lbl)

	_feedback_panel.position = Vector2(136.0, 506.0)
	_feedback_panel.size = Vector2(880.0, 38.0)
	_btn_row.position = Vector2(176.0, 558.0)
	_hint_btn.visible = not _hints.is_empty()
	_hint_btn.text = "Gợi ý (0/%d)" % _hints.size() if not _hints.is_empty() else "Gợi ý"
	_primary_btn.visible = true
	_primary_btn.custom_minimum_size.x = 222.0
	_primary_btn.text = String(cfg.get("primary_text", "Xác nhận"))
	_refresh_lock()


# ---------------------------------------------------------------------------
# 4. NIGHTMARE — Giằng khỏi bàn tay ma
# ---------------------------------------------------------------------------

func _build_nightmare(cfg: Dictionary) -> void:
	_seq_symbols = cfg.get("symbols", [])
	_seq_solution = []
	for v in cfg.get("solution", []):
		_seq_solution.append(int(v))
	_seq_input_index = 0
	_seq_accepting = false
	_seq_flash_time = float(cfg.get("flash_duration", 0.56))
	_seq_gap_time = float(cfg.get("gap_duration", 0.24))

	_make_soft_glow(Vector2(576.0, 334.0), Vector2(960.0, 280.0), Color(0.78, 0.56, 0.92, 0.26))
	_make_badge(String(cfg.get("badge_text", "")), 12.0)
	_make_title(String(cfg.get("title", "Ác mộng")), Vector2(156, 26), Vector2(840, 42), 33, _palette["title"])
	_make_stage_label(String(cfg.get("subtitle", "")), Vector2(116, 67), Vector2(920, 18), _f_sans, 12, _palette["subtitle"], 2)
	_make_stage_label(String(cfg.get("clue", "")), Vector2(186, 89), Vector2(780, 24), _f_serif_italic, 16, _palette["clue"], 2)

	_seq_orbs = _ProgressOrbs.new()
	_seq_orbs.total_steps = _seq_solution.size()
	_seq_orbs.filled_count = 0
	_seq_orbs.active_index = -1
	_seq_orbs.position = Vector2(326, 120)
	_seq_orbs.size = Vector2(500, 32)
	_add_dyn(_seq_orbs)

	var count := _seq_symbols.size()
	var spacing := 228.0
	var start_x := STAGE_SIZE.x * 0.5 - float(count - 1) * spacing * 0.5
	for i in range(count):
		var sym: Dictionary = _seq_symbols[i]
		var lbl_txt := String(sym.get("label", ""))
		var b := _SigilOrb.new()
		b.position = Vector2(start_x + float(i) * spacing - 96.0, 236.0)
		b.size = Vector2(192.0, 212.0)
		b.caption = lbl_txt
		b.accent = sym.get("color", Color(0.8, 0.88, 1.0))
		b.sigil_tex = _sigil_texture_for(lbl_txt)
		b.title_font = _f_serif_bold
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_make_empty_button_style(b)
		b.pressed.connect(_on_seq_pressed.bind(i))
		_add_dyn(b)
		_seq_buttons.append(b)

	_feedback_panel.position = Vector2(116.0, 472.0)
	_feedback_panel.size = Vector2(920.0, 42.0)
	_btn_row.position = Vector2(176.0, 528.0)
	_hint_btn.visible = true
	_hint_btn.text = "Xem lại"
	_hint_btn.disabled = true
	_primary_btn.visible = false

	_start_sequence_playback()


# ---------------------------------------------------------------------------
# Logic: "order"
# ---------------------------------------------------------------------------

func _init_order_state(cfg: Dictionary) -> void:
	_items = cfg.get("items", [])
	_slots_caption = String(cfg.get("slots_caption", ""))
	_solution = []
	for v in cfg.get("solution", []):
		_solution.append(int(v))
	var n_items := _items.size()
	var n_slots := _solution.size()
	if n_slots <= 0 or n_slots > n_items:
		n_slots = n_items
	_slots.clear()
	_slot_locked.clear()
	_tray.clear()
	for i in range(n_slots):
		_slots.append(-1)
		_slot_locked.append(false)
	for i in range(n_items):
		_tray.append(i)


func _shuffled_indices(count: int) -> Array[int]:
	var arr: Array[int] = []
	for i in range(count):
		arr.append(i)
	arr.shuffle()
	return arr


func _refresh_order() -> void:
	var filled := 0
	for i in range(_slot_buttons.size()):
		var item_idx := int(_slots[i])
		if item_idx >= 0:
			filled += 1
		var selected := (_selected_source == "slot" and _selected_slot == i)
		if _theme_id == "kitchen":
			var jb: _JarTile = _slot_buttons[i]
			jb.ghost = item_idx < 0
			jb.selected = selected
			if item_idx >= 0 and item_idx < _items.size():
				var it: Dictionary = _items[item_idx]
				jb.caption = String(it.get("label", "?"))
				jb.jar_tex = _jar_texture_for(jb.caption)
			else:
				jb.caption = ""
				jb.jar_tex = null
			jb.queue_redraw()
		else:
			var pb: _PaperTile = _slot_buttons[i]
			pb.ghost = item_idx < 0
			pb.selected = selected
			if item_idx >= 0 and item_idx < _items.size():
				var it2: Dictionary = _items[item_idx]
				pb.caption = String(it2.get("label", "?"))
				pb.item_seed = item_idx
			else:
				pb.caption = ""
				pb.item_seed = i
			pb.queue_redraw()

	# Sắp lại các mảnh còn lại trong khay căn giữa đẹp mắt
	var visible_items: Array[int] = []
	for idx in _tray_buttons.keys():
		var item_i := int(idx)
		var btn: Button = _tray_buttons[idx]
		var in_tray := _tray.has(item_i)
		btn.visible = in_tray
		if in_tray:
			visible_items.append(item_i)
		var sel := (_selected_source == "tray" and _selected_item == item_i)
		if _theme_id == "kitchen":
			var jt: _JarTile = btn as _JarTile
			jt.ghost = false
			jt.selected = sel
			var it3: Dictionary = _items[item_i]
			jt.caption = String(it3.get("label", "?"))
			jt.jar_tex = _jar_texture_for(jt.caption)
			jt.queue_redraw()
		else:
			var pt: _PaperTile = btn as _PaperTile
			pt.ghost = false
			pt.selected = sel
			var it4: Dictionary = _items[item_i]
			pt.caption = String(it4.get("label", "?"))
			pt.item_seed = item_i
			pt.queue_redraw()

	if _theme_id == "kitchen":
		var cnt := visible_items.size()
		var sp := 142.0
		var x0 := STAGE_SIZE.x * 0.5 - float(cnt - 1) * sp * 0.5
		for k in range(cnt):
			var jb2: Button = _tray_buttons[visible_items[k]]
			jb2.position = Vector2(x0 + float(k) * sp - jb2.size.x * 0.5, 408.0)
	else:
		var total_v := visible_items.size()
		var top_n := int(ceil(float(total_v) * 0.5)) if total_v > 5 else total_v
		var bot_n := total_v - top_n
		for k in range(total_v):
			var row_i := 0 if k < top_n else 1
			var col_i := k if row_i == 0 else (k - top_n)
			var row_cnt := top_n if row_i == 0 else bot_n
			var sp_p := 152.0
			var rx0 := STAGE_SIZE.x * 0.5 - float(row_cnt - 1) * sp_p * 0.5
			var ry := 316.0 if row_i == 0 else 404.0
			var pb2: Button = _tray_buttons[visible_items[k]]
			pb2.position = Vector2(rx0 + float(col_i) * sp_p - pb2.size.x * 0.5, ry)

	if _order_status_label:
		var st := "Đã xếp: %d / %d" % [filled, _slots.size()]
		if not _slots_caption.is_empty():
			st = "%s   •   %s" % [_slots_caption, st]
		_order_status_label.text = st
	if _reset_btn:
		_reset_btn.disabled = (filled == 0)


func _clear_selection() -> void:
	_selected_item = -1
	_selected_source = ""
	_selected_slot = -1


func _on_reset_order_pressed() -> void:
	if not _active or _finished or _kind != "order":
		return
	for i in range(_slots.size()):
		if not _slot_locked[i] and int(_slots[i]) >= 0:
			_tray.append(int(_slots[i]))
			_slots[i] = -1
	_clear_selection()
	_raw_feedback("", _palette["feedback_info"])
	_refresh_order()


func _on_tray_bg_input(event: InputEvent) -> void:
	if not _active or _finished or _kind != "order":
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _selected_source == "slot" and _selected_slot >= 0 and not _slot_locked[_selected_slot]:
			var old_item := int(_slots[_selected_slot])
			if old_item >= 0:
				_tray.append(old_item)
				_slots[_selected_slot] = -1
			_clear_selection()
			_refresh_order()
			_after_order_change()


func _on_slot_gui_input(event: InputEvent, slot_idx: int) -> void:
	if not _active or _finished or _kind != "order":
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if slot_idx >= 0 and slot_idx < _slots.size() and not _slot_locked[slot_idx]:
			var occupant := int(_slots[slot_idx])
			if occupant >= 0:
				_tray.append(occupant)
				_slots[slot_idx] = -1
				_clear_selection()
				_refresh_order()
				_after_order_change()


func _on_tray_pressed(item_idx: int) -> void:
	if not _active or _finished or _kind != "order" or not _tray.has(item_idx):
		return
	if _selected_source == "tray" and _selected_item == item_idx:
		_clear_selection()
	elif _selected_source == "slot":
		var s := _selected_slot
		if s >= 0 and s < _slots.size() and not _slot_locked[s]:
			var old_item := int(_slots[s])
			if old_item >= 0:
				_tray.append(old_item)
			_tray.erase(item_idx)
			_slots[s] = item_idx
			_clear_selection()
	else:
		_selected_item = item_idx
		_selected_source = "tray"
		_selected_slot = -1
	_refresh_order()
	_after_order_change()


func _on_slot_pressed(slot_idx: int) -> void:
	if not _active or _finished or _kind != "order":
		return
	if slot_idx < 0 or slot_idx >= _slots.size() or _slot_locked[slot_idx]:
		return
	var occupant := int(_slots[slot_idx])
	if _selected_item == -1:
		if occupant >= 0:
			_selected_item = occupant
			_selected_source = "slot"
			_selected_slot = slot_idx
		_refresh_order()
		return
	if _selected_source == "slot":
		if _selected_slot == slot_idx:
			_clear_selection()
			_refresh_order()
			return
		var from_s := _selected_slot
		if from_s >= 0 and from_s < _slots.size() and not _slot_locked[from_s]:
			var a := int(_slots[from_s])
			var b := int(_slots[slot_idx])
			_slots[from_s] = b
			_slots[slot_idx] = a
		_clear_selection()
		_refresh_order()
		_after_order_change()
	else:
		if occupant >= 0:
			_tray.append(occupant)
		_tray.erase(_selected_item)
		_slots[slot_idx] = _selected_item
		_clear_selection()
		_refresh_order()
		_after_order_change()


func _all_slots_filled() -> bool:
	for v in _slots:
		if int(v) < 0:
			return false
	return true


func _order_is_correct() -> bool:
	if _slots.size() != _solution.size():
		return false
	for i in range(_slots.size()):
		if int(_slots[i]) != int(_solution[i]):
			return false
	return true


func _after_order_change() -> void:
	if _finished:
		return
	if _all_slots_filled():
		if _order_is_correct():
			_finish_solved()
		else:
			_set_feedback(String(_config.get("wrong_text", "Chưa đúng thứ tự… Hãy đọc lại gợi ý rồi thử lại.")), true)
			_shake_stage()
	else:
		_raw_feedback("", _palette["feedback_info"])


# ---------------------------------------------------------------------------
# Logic: "lock"
# ---------------------------------------------------------------------------

func _on_wheel_step(idx: int, dir: int) -> void:
	if not _active or _finished or _kind != "lock" or _lock_symbols.is_empty():
		return
	_lock_current[idx] = posmod(int(_lock_current[idx]) + dir, _lock_symbols.size())
	_raw_feedback("", _palette["feedback_info"])
	if idx >= 0 and idx < _lock_dials.size():
		var dial: _StoneDial = _lock_dials[idx]
		dial.pulse = 1.0
	_refresh_lock()


func _on_wheel_icon_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_on_wheel_step(idx, 1)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_on_wheel_step(idx, -1)


func _refresh_lock() -> void:
	for i in range(_lock_dials.size()):
		if _lock_symbols.is_empty():
			continue
		var sym: Dictionary = _lock_symbols[int(_lock_current[i])]
		var dial: _StoneDial = _lock_dials[i]
		var icon_name := String(sym.get("icon", "moon"))
		dial.rune_tex = _rune_textures.get(icon_name, null) as Texture2D
		dial.accent = sym.get("color", Color(0.7, 0.88, 1.0))
		dial.queue_redraw()
		var lbl: Label = _lock_names[i]
		lbl.text = String(sym.get("label", ""))


func _submit_lock() -> void:
	if _finished or not _active or _kind != "lock":
		return
	for i in range(_lock_solution.size()):
		if int(_lock_current[i]) != int(_lock_solution[i]):
			_set_feedback(String(_config.get("wrong_text", "Ký hiệu này chưa đúng… Phiến đá vẫn im lìm.")), true)
			_shake_stage()
			return
	_finish_solved()


# ---------------------------------------------------------------------------
# Logic: "sequence"
# ---------------------------------------------------------------------------

func _start_sequence_playback() -> void:
	if _finished or not _active or _kind != "sequence":
		return
	_run_id += 1
	var my_run := _run_id
	_seq_accepting = false
	_seq_input_index = 0
	_hint_btn.disabled = true
	_set_feedback(String(_config.get("watch_text", "Quan sát thứ tự ánh sáng…")), false)
	for b in _seq_buttons:
		b.lit = false
		b.queue_redraw()
	if _seq_orbs:
		_seq_orbs.filled_count = 0
		_seq_orbs.active_index = -1
		_seq_orbs.queue_redraw()

	await get_tree().create_timer(0.55).timeout
	for step_i in range(_seq_solution.size()):
		if not is_inside_tree() or my_run != _run_id or _finished or not _active:
			return
		var idx := int(_seq_solution[step_i])
		if idx < 0 or idx >= _seq_buttons.size():
			continue
		var b: _SigilOrb = _seq_buttons[idx]
		b.lit = true
		b.queue_redraw()
		if _seq_orbs:
			_seq_orbs.active_index = step_i
			_seq_orbs.active_color = b.accent
			_seq_orbs.queue_redraw()
		await get_tree().create_timer(_seq_flash_time).timeout
		if not is_inside_tree() or my_run != _run_id or _finished or not _active:
			return
		b.lit = false
		b.queue_redraw()
		if _seq_orbs:
			_seq_orbs.active_index = -1
			_seq_orbs.queue_redraw()
		await get_tree().create_timer(_seq_gap_time).timeout
	if not is_inside_tree() or my_run != _run_id or _finished or not _active:
		return
	_seq_accepting = true
	_hint_btn.disabled = false
	_set_feedback(String(_config.get("input_text", "Giờ hãy nhấn lại theo đúng thứ tự!")), false)


func _on_seq_pressed(idx: int) -> void:
	if not _active or _finished or _kind != "sequence" or not _seq_accepting:
		return
	if idx < 0 or idx >= _seq_buttons.size():
		return
	_flash_sigil(_seq_buttons[idx])
	if _seq_input_index < _seq_solution.size() and idx == int(_seq_solution[_seq_input_index]):
		_seq_input_index += 1
		if _seq_orbs:
			_seq_orbs.filled_count = _seq_input_index
			_seq_orbs.active_index = -1
			_seq_orbs.queue_redraw()
		if _seq_input_index >= _seq_solution.size():
			_seq_accepting = false
			_hint_btn.disabled = true
			_finish_solved()
	else:
		_seq_accepting = false
		_hint_btn.disabled = true
		if _seq_orbs:
			_seq_orbs.filled_count = 0
			_seq_orbs.active_index = -1
			_seq_orbs.queue_redraw()
		_set_feedback(String(_config.get("wrong_text", "Sai thứ tự rồi… Nhìn lại nhé!")), true)
		_shake_stage()
		_replay_sequence_later()


func _flash_sigil(b: _SigilOrb) -> void:
	b.lit = true
	b.queue_redraw()
	var my_run := _run_id
	await get_tree().create_timer(0.20).timeout
	if is_inside_tree() and my_run == _run_id and is_instance_valid(b):
		b.lit = false
		b.queue_redraw()


func _replay_sequence_later() -> void:
	await get_tree().create_timer(0.95).timeout
	if is_inside_tree() and _active and not _finished and _kind == "sequence":
		_start_sequence_playback()
