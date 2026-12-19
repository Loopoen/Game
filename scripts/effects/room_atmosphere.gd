extends Node2D

@export_enum("living_room", "kitchen", "trail", "river", "road", "home_night", "spirit_crossroads") var room_type: String = "living_room"
@export var peaceful_mode: bool = false

var _canvas_mod: CanvasModulate
var _base_ambient: Color
var _dark_ambient: Color
var _peaceful_ambient: Color
var _vignette_rect: TextureRect
var _flicker_lights: Array[Dictionary] = []
var _window_lights: Array[Dictionary] = []
var _fx_layer: Node2D
var _time := 0.0

var _lightning_timer := 7.0
var _lightning_strength := 0.0

var _rain_drops: Array[Dictionary] = []
var _leaks: Array[Dictionary] = []
var _dust: Array[Dictionary] = []
var _smoke: Array[Dictionary] = []
var _fog_wisps: Array[Dictionary] = []
var _river_ripples: Array[Dictionary] = []


func _ready() -> void:
	var light_tex := _create_radial_light_texture()

	_canvas_mod = CanvasModulate.new()
	match room_type:
		"kitchen":
			_dark_ambient = Color(0.31, 0.29, 0.36, 1.0)
			_peaceful_ambient = Color(0.76, 0.70, 0.61, 1.0)
		"trail":
			_dark_ambient = Color(0.28, 0.31, 0.42, 1.0)
			_peaceful_ambient = _dark_ambient
		"river":
			_dark_ambient = Color(0.34, 0.38, 0.50, 1.0)
			_peaceful_ambient = _dark_ambient
		"road":
			_dark_ambient = Color(0.30, 0.34, 0.45, 1.0)
			_peaceful_ambient = _dark_ambient
		"home_night":
			_dark_ambient = Color(0.26, 0.25, 0.34, 1.0)
			_peaceful_ambient = _dark_ambient
		"spirit_crossroads":
			_dark_ambient = Color(0.24, 0.29, 0.44, 1.0)
			_peaceful_ambient = _dark_ambient
		_:
			_dark_ambient = Color(0.36, 0.34, 0.42, 1.0)
			_peaceful_ambient = Color(0.78, 0.72, 0.63, 1.0)

	_base_ambient = _peaceful_ambient if peaceful_mode else _dark_ambient
	_canvas_mod.color = _base_ambient
	add_child(_canvas_mod)

	match room_type:
		"living_room":
			_add_light(light_tex, Vector2(330, 260), Color(1.0, 0.67, 0.28), 1.45, 2.8, true, 0.14, 7.5)
			_add_light(light_tex, Vector2(756, 228), Color(1.0, 0.35, 0.16), 0.72, 1.35, true, 0.08, 4.2)
			_add_light(light_tex, Vector2(540, 232), Color(0.95, 0.60, 0.28), 0.55, 1.55, true, 0.06, 5.1)
			_add_light(light_tex, Vector2(758, 225), Color(0.45, 0.62, 0.90), 0.62, 2.2, false, 0.0, 0.0, true)
			_leaks = [
				{"x": 675.0, "top_y": 140.0, "bot_y": 512.0, "y": 240.0, "speed": 370.0, "ripple": 0.0},
				{"x": 676.0, "top_y": 150.0, "bot_y": 356.0, "y": 180.0, "speed": 340.0, "ripple": 0.4},
			]
			_init_side_rain()
			_init_dust()
		"kitchen":
			_add_light(light_tex, Vector2(525, 316), Color(1.0, 0.48, 0.16), 1.65, 3.0, true, 0.22, 9.2)
			_add_light(light_tex, Vector2(882, 490), Color(1.0, 0.68, 0.30), 1.25, 2.15, true, 0.12, 6.8)
			_add_light(light_tex, Vector2(748, 215), Color(0.42, 0.58, 0.88), 0.58, 2.0, false, 0.0, 0.0, true)
			_add_light(light_tex, Vector2(531, 610), Color(0.76, 0.56, 0.38), 0.48, 1.45, false, 0.0, 0.0)
			_add_light(light_tex, Vector2(936, 378), Color(0.48, 0.68, 0.96), 0.62, 1.4, true, 0.08, 3.2, true)
			_leaks = [
				{"x": 700.0, "top_y": 80.0, "bot_y": 296.0, "y": 130.0, "speed": 360.0, "ripple": 0.2},
				{"x": 684.0, "top_y": 160.0, "bot_y": 516.0, "y": 320.0, "speed": 385.0, "ripple": 0.6},
			]
			for i in range(10):
				_smoke.append({
					"x": 500.0 + randf() * 55.0,
					"y": 285.0 - randf() * 110.0,
					"r": 7.0 + randf() * 10.0,
					"vy": 18.0 + randf() * 14.0,
					"phase": randf() * TAU,
				})
			_init_side_rain()
			_init_dust()
		"trail":
			_add_light(light_tex, Vector2(220, 410), Color(0.55, 0.70, 0.95), 0.85, 3.0, false, 0.0, 0.0, true)
			_add_light(light_tex, Vector2(620, 405), Color(0.50, 0.66, 0.92), 0.78, 3.2, false, 0.0, 0.0, true)
			_add_light(light_tex, Vector2(1040, 420), Color(0.60, 0.78, 1.0), 1.05, 3.4, true, 0.08, 2.4, true)
			_lightning_timer = 4.5
			_init_full_rain(95)
			_init_fog(14)
		"river":
			_add_light(light_tex, Vector2(840, 260), Color(0.60, 0.78, 1.0), 1.25, 4.4, true, 0.06, 1.8, true)
			_add_light(light_tex, Vector2(460, 430), Color(0.55, 0.68, 0.90), 0.85, 3.1, false, 0.0, 0.0, true)
			_lightning_timer = 11.0
			_init_full_rain(85)
			_init_fog(10)
			for i in range(14):
				_river_ripples.append({
					"x": 610.0 + randf() * 510.0,
					"y": 220.0 + randf() * 380.0,
					"t": randf(),
					"speed": 0.55 + randf() * 0.55,
				})
		"road":
			_add_light(light_tex, Vector2(860, 240), Color(1.0, 0.78, 0.42), 1.35, 3.4, true, 0.10, 4.5)
			_add_light(light_tex, Vector2(360, 340), Color(0.50, 0.66, 0.92), 0.85, 3.2, false, 0.0, 0.0, true)
			_lightning_timer = 12.0
			_init_full_rain(90)
			_init_fog(12)
		"home_night":
			_add_light(light_tex, Vector2(330, 260), Color(1.0, 0.62, 0.25), 1.25, 2.5, true, 0.10, 6.0)
			_add_light(light_tex, Vector2(758, 225), Color(0.42, 0.58, 0.88), 0.55, 2.0, false, 0.0, 0.0, true)
			_lightning_timer = 15.0
			_init_side_rain()
			_init_dust()
		"spirit_crossroads":
			_add_light(light_tex, Vector2(576, 330), Color(0.52, 0.72, 0.98), 0.92, 4.0, true, 0.08, 1.4, true)
			_add_light(light_tex, Vector2(576, 120), Color(0.44, 0.64, 0.95), 0.80, 3.2, false, 0.0, 0.0, true)
			_lightning_timer = 9999.0
			_init_fog(22)
			for i in range(28):
				_dust.append({
					"x": 60.0 + randf() * 1032.0,
					"y": 60.0 + randf() * 540.0,
					"r": 1.3 + randf() * 1.8,
					"vx": -6.0 + randf() * 12.0,
					"vy": -10.0 - randf() * 12.0,
					"phase": randf() * TAU,
				})

	_fx_layer = _AtmosphereCanvas.new(self)
	_fx_layer.z_index = 20
	add_child(_fx_layer)

	_add_vignette_overlay()
	_apply_mode_immediate()


func set_peaceful(is_peaceful: bool, duration := 1.6) -> void:
	peaceful_mode = is_peaceful
	var target_col := _peaceful_ambient if peaceful_mode else _dark_ambient
	var target_vig := 0.28 if peaceful_mode else 1.0
	if duration <= 0.05:
		_base_ambient = target_col
		if _canvas_mod:
			_canvas_mod.color = _base_ambient
		if _vignette_rect:
			_vignette_rect.modulate.a = target_vig
		return

	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "_base_ambient", target_col, duration)
	if _vignette_rect:
		tw.tween_property(_vignette_rect, "modulate:a", target_vig, duration)


func _apply_mode_immediate() -> void:
	_base_ambient = _peaceful_ambient if peaceful_mode else _dark_ambient
	if _canvas_mod:
		_canvas_mod.color = _base_ambient
	if _vignette_rect:
		_vignette_rect.modulate.a = 0.28 if peaceful_mode else 1.0


func _init_side_rain() -> void:
	for i in range(34):
		_rain_drops.append({
			"x": 965.0 + randf() * 195.0,
			"y": randf() * 648.0,
			"len": 16.0 + randf() * 18.0,
			"speed": 460.0 + randf() * 180.0,
			"min_x": 955.0,
			"max_x": 1185.0,
		})


func _init_full_rain(count: int) -> void:
	for i in range(count):
		_rain_drops.append({
			"x": randf() * 1240.0,
			"y": randf() * 648.0,
			"len": 18.0 + randf() * 22.0,
			"speed": 520.0 + randf() * 220.0,
			"min_x": -40.0,
			"max_x": 1240.0,
		})


func _init_dust() -> void:
	for i in range(26):
		_dust.append({
			"x": 150.0 + randf() * 820.0,
			"y": 140.0 + randf() * 430.0,
			"r": 1.0 + randf() * 1.4,
			"vx": -4.0 + randf() * 8.0,
			"vy": -3.0 + randf() * 6.0,
			"phase": randf() * TAU,
		})


func _init_fog(count: int) -> void:
	for i in range(count):
		_fog_wisps.append({
			"x": randf() * 1200.0,
			"y": 290.0 + randf() * 280.0,
			"rx": 75.0 + randf() * 95.0,
			"vx": -14.0 - randf() * 20.0,
			"alpha": 0.045 + randf() * 0.045,
			"phase": randf() * TAU,
		})


func _process(delta: float) -> void:
	_time += delta

	var light_mul := 0.52 if peaceful_mode else 1.0
	for item in _flicker_lights:
		var light: PointLight2D = item["node"]
		var base_e: float = item["base_energy"] * light_mul
		var amp: float = item["amp"] * light_mul
		var spd: float = item["speed"]
		var ph: float = item["phase"]
		var wave := sin(_time * spd + ph) * 0.55 + sin(_time * spd * 2.3 + ph * 1.7) * 0.30 + sin(_time * spd * 4.7) * 0.15
		light.energy = base_e + wave * amp

	if not peaceful_mode:
		_lightning_timer -= delta
		if _lightning_timer <= 0.0:
			_lightning_strength = 1.0
			_lightning_timer = randf_range(8.0, 15.0) if room_type == "trail" else randf_range(11.0, 19.0)
	else:
		_lightning_strength = 0.0

	if _lightning_strength > 0.0:
		_lightning_strength = maxf(_lightning_strength - delta * 3.6, 0.0)
		var flash := _lightning_strength * (0.6 + 0.4 * absf(sin(_time * 42.0)))
		_canvas_mod.color = _base_ambient.lerp(Color(0.62, 0.72, 0.90, 1.0), flash * 0.48)
		for witem in _window_lights:
			var wlight: PointLight2D = witem["node"]
			wlight.energy = witem["base_energy"] + flash * 1.15
	else:
		_canvas_mod.color = _base_ambient
		for witem in _window_lights:
			var wlight: PointLight2D = witem["node"]
			wlight.energy = witem["base_energy"] * (0.25 if peaceful_mode else 1.0)

	for d in _rain_drops:
		d["y"] += d["speed"] * delta
		d["x"] -= d["speed"] * 0.22 * delta
		if d["y"] > 665.0 or d["x"] < d["min_x"]:
			d["y"] = -20.0 - randf() * 60.0
			d["x"] = d["min_x"] + 20.0 + randf() * (d["max_x"] - d["min_x"])

	for lk in _leaks:
		lk["y"] += lk["speed"] * delta
		if lk["y"] >= lk["bot_y"]:
			lk["y"] = lk["top_y"] - randf() * 90.0
			lk["ripple"] = 0.01
		if lk["ripple"] > 0.0:
			lk["ripple"] += delta * 1.6
			if lk["ripple"] >= 1.0:
				lk["ripple"] = 0.0

	for m in _dust:
		m["x"] += (m["vx"] + sin(_time * 0.7 + m["phase"]) * 3.0) * delta
		m["y"] += m["vy"] * delta
		if m["x"] < 140.0: m["x"] = 960.0
		elif m["x"] > 960.0: m["x"] = 140.0
		if m["y"] < 130.0: m["y"] = 570.0
		elif m["y"] > 570.0: m["y"] = 130.0

	for s in _smoke:
		s["y"] -= s["vy"] * delta
		s["x"] += sin(_time * 1.4 + s["phase"]) * 9.0 * delta
		if s["y"] < 155.0:
			s["y"] = 290.0
			s["x"] = 498.0 + randf() * 56.0

	for f in _fog_wisps:
		f["x"] += f["vx"] * delta
		if f["x"] < -f["rx"] * 1.5:
			f["x"] = 1152.0 + f["rx"] * 1.2

	for rp in _river_ripples:
		rp["t"] += rp["speed"] * delta
		if rp["t"] >= 1.0:
			rp["t"] = 0.0
			rp["x"] = 610.0 + randf() * 510.0
			rp["y"] = 220.0 + randf() * 380.0

	_fx_layer.queue_redraw()


func _add_light(
	tex: Texture2D,
	pos: Vector2,
	col: Color,
	energy: float,
	scale_val: float,
	flicker: bool,
	amp: float,
	speed: float,
	is_window: bool = false
) -> void:
	var light := PointLight2D.new()
	light.position = pos
	light.texture = tex
	light.color = col
	light.energy = energy
	light.texture_scale = scale_val
	light.blend_mode = Light2D.BLEND_MODE_ADD
	add_child(light)
	if flicker:
		_flicker_lights.append({
			"node": light,
			"base_energy": energy,
			"amp": amp,
			"speed": speed,
			"phase": randf() * TAU,
		})
	if is_window:
		_window_lights.append({
			"node": light,
			"base_energy": energy,
		})


func _create_radial_light_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.32, 0.68, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 0.55),
		Color(1.0, 1.0, 1.0, 0.14),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex


func _add_vignette_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.48, 0.78, 1.0])
	var edge_alpha := 0.88 if room_type == "trail" else 0.82
	grad.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.0),
		Color(0.02, 0.02, 0.04, 0.14),
		Color(0.02, 0.02, 0.04, 0.52),
		Color(0.01, 0.01, 0.02, edge_alpha),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 512
	tex.height = 512
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)

	_vignette_rect = TextureRect.new()
	_vignette_rect.texture = tex
	_vignette_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_vignette_rect)


class _AtmosphereCanvas extends Node2D:
	var owner_fx: Node2D

	func _init(p_owner: Node2D) -> void:
		owner_fx = p_owner

	func _draw() -> void:
		for f in owner_fx._fog_wisps:
			var a: float = f["alpha"] * (0.75 + 0.25 * sin(owner_fx._time * 0.8 + f["phase"]))
			draw_set_transform(Vector2(f["x"], f["y"]), 0.0, Vector2(1.0, 0.35))
			draw_circle(Vector2.ZERO, f["rx"], Color(0.62, 0.72, 0.85, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		for rp in owner_fx._river_ripples:
			var t: float = rp["t"]
			var rx := 4.0 + t * 20.0
			draw_set_transform(Vector2(rp["x"], rp["y"]), 0.0, Vector2(1.0, 0.42))
			draw_arc(Vector2.ZERO, rx, 0.0, TAU, 18, Color(0.70, 0.82, 0.96, (1.0 - t) * 0.38), 1.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		if not owner_fx.peaceful_mode and owner_fx.room_type != "spirit_crossroads":
			var rain_alpha := 0.36 if owner_fx.room_type in ["trail", "river", "road"] else 0.30
			for d in owner_fx._rain_drops:
				var p1 := Vector2(d["x"], d["y"])
				var p2 := p1 + Vector2(-d["len"] * 0.22, d["len"])
				draw_line(p1, p2, Color(0.70, 0.80, 0.95, rain_alpha), 1.2)

			for lk in owner_fx._leaks:
				if lk["y"] >= lk["top_y"]:
					var dp := Vector2(lk["x"], lk["y"])
					draw_line(dp - Vector2(0, 7), dp, Color(0.72, 0.82, 0.94, 0.52), 1.4)
				var rip: float = lk["ripple"]
				if rip > 0.0:
					var rad := 3.0 + rip * 16.0
					var col := Color(0.74, 0.84, 0.94, (1.0 - rip) * 0.45)
					draw_arc(Vector2(lk["x"], lk["bot_y"]), rad, 0.0, TAU, 18, col, 1.0)

		# Rising warm hearth/cooking steam-smoke above kitchen stove
		for s in owner_fx._smoke:
			var prog := clampf((290.0 - s["y"]) / 135.0, 0.0, 1.0)
			var alpha := sin(prog * PI) * (0.14 if owner_fx.peaceful_mode else 0.20)
			var scol := Color(0.85, 0.82, 0.78, alpha) if owner_fx.peaceful_mode else Color(0.18, 0.17, 0.20, alpha)
			draw_circle(Vector2(s["x"], s["y"]), s["r"] * (0.7 + prog * 1.1), scol)

		# Floating dust motes / ghostly spirit wisps
		for m in owner_fx._dust:
			var alpha := 0.16 + 0.14 * sin(owner_fx._time * 1.5 + m["phase"])
			var dcol := Color(0.68, 0.88, 1.0, alpha * 1.45) if owner_fx.room_type == "spirit_crossroads" else (Color(1.0, 0.92, 0.70, alpha) if owner_fx.peaceful_mode else Color(0.95, 0.85, 0.65, alpha))
			draw_circle(Vector2(m["x"], m["y"]), m["r"], dcol)
