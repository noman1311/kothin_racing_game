extends Node2D

# 0=MiniMax, 1=MonteCarlo
var selected_option: int = 0

const OPTIONS = [
	{"label": "MiniMax  vs  MiniMax",      "a": 0, "b": 0},
	{"label": "MiniMax  vs  Monte Carlo",  "a": 0, "b": 1},
	{"label": "Monte Carlo  vs  Monte Carlo", "a": 1, "b": 1},
]

const COLOR_BG      = Color(0.06, 0.06, 0.12)
const COLOR_ACCENT  = Color(0.2, 0.7, 1.0)
const COLOR_ACCENT2 = Color(1.0, 0.35, 0.2)
const COLOR_TEXT    = Color(0.92, 0.92, 0.96)
const COLOR_LABEL   = Color(0.55, 0.55, 0.7)
const COLOR_PANEL   = Color(0.12, 0.12, 0.20)
const COLOR_SELECT  = Color(0.18, 0.38, 0.68)
const COLOR_HOVER   = Color(0.16, 0.26, 0.46)
const COLOR_GOLD    = Color(1.0, 0.85, 0.1)
const COLOR_NITRO   = Color(0.8, 0.4, 1.0)

var font: Font
var hover_index: int = -1
var button_rects: Array = []
var start_rect: Rect2
var anim_t: float = 0.0

func _ready():
	font = ThemeDB.fallback_font

func _process(delta: float) -> void:
	anim_t += delta
	queue_redraw()

func _draw() -> void:
	var vp = get_viewport_rect().size
	var cx = vp.x / 2.0
	var cy = vp.y / 2.0

	# Background gradient effect
	draw_rect(Rect2(Vector2.ZERO, vp), COLOR_BG)

	# Animated road lines
	for i in range(12):
		var t = fmod(anim_t * 0.3 + i * 0.085, 1.0)
		var x = lerp(cx - 350.0, cx + 350.0, t)
		var alpha = sin(t * PI) * 0.15
		draw_line(Vector2(x, vp.y - 80), Vector2(x + 30, vp.y - 80), Color(1, 1, 0.5, alpha), 2)

	# Header glow
	draw_rect(Rect2(0, 0, vp.x, 110), Color(0.08, 0.08, 0.18))
	draw_rect(Rect2(0, 108, vp.x, 2), COLOR_ACCENT * 0.6)

	# Game title
	_draw_shadow_text("🏍  AI BIKE RACING", Vector2(cx, 55), 44, COLOR_ACCENT, true)
	_draw_text("Adversarial Search Algorithms in Action", Vector2(cx, 88), 15, COLOR_LABEL, true)

	# Subtitle
	_draw_text("SELECT MATCHUP", Vector2(cx, 155), 18, COLOR_GOLD, true)

	# Option buttons
	button_rects.clear()
	var by = 185.0
	for i in range(OPTIONS.size()):
		var opt = OPTIONS[i]
		var bx = cx - 250.0
		var bw = 500.0
		var bh = 64.0
		var br = Rect2(bx, by, bw, bh)
		button_rects.append(br)

		var is_sel = (i == selected_option)
		var is_hov = (i == hover_index)

		var bg_col = COLOR_SELECT if is_sel else (COLOR_HOVER if is_hov else COLOR_PANEL)
		draw_rect(br, bg_col)

		if is_sel:
			draw_rect(Rect2(bx, by, 4, bh), COLOR_ACCENT)
			draw_rect(Rect2(bx + bw - 4, by, 4, bh), COLOR_ACCENT2)

		var text_col = COLOR_TEXT if is_sel else COLOR_LABEL
		_draw_text(opt["label"], Vector2(cx, by + bh / 2 + 6), 20, text_col, true)

		# Algo tags
		var tag_a = "MiniMax" if opt["a"] == 0 else "Monte Carlo"
		var tag_b = "MiniMax" if opt["b"] == 0 else "Monte Carlo"
		_draw_tag(tag_a, Vector2(bx + 80, by + bh / 2), COLOR_ACCENT)
		_draw_tag(tag_b, Vector2(bx + bw - 80, by + bh / 2), COLOR_ACCENT2)

		by += bh + 10.0

	# START button
	var sbx = cx - 140.0
	var sby = by + 20.0
	var sbw = 280.0
	var sbh = 54.0
	start_rect = Rect2(sbx, sby, sbw, sbh)

	var start_hov = start_rect.has_point(get_viewport().get_mouse_position())
	var start_col = COLOR_ACCENT if start_hov else Color(0.14, 0.14, 0.26)
	draw_rect(start_rect, start_col)
	_draw_text("▶  START RACE", Vector2(cx, sby + sbh / 2 + 6), 22,
		(Color(0.05, 0.05, 0.1) if start_hov else COLOR_TEXT), true)

	# Info section
	var iy = sby + sbh + 40.0
	draw_rect(Rect2(cx - 300, iy, 600, 120), COLOR_PANEL)
	draw_rect(Rect2(cx - 300, iy, 600, 26), Color(0.1, 0.1, 0.2))
	_draw_text("HOW TO PLAY", Vector2(cx, iy + 16), 13, COLOR_GOLD, true)

	var info_lines = [
		"Two AI bikes race to the finish line (%d units away)" % GameState.FINISH_LINE,
		"Each round: ATTACK (if behind), DODGE (shield + slows), NITRO (boost, limited), or MOVE",
		"Press R to restart  |  ESC to return to menu"
	]
	for j in range(info_lines.size()):
		_draw_text(info_lines[j], Vector2(cx, iy + 44 + j * 22), 12, COLOR_LABEL, true)

	# Keyboard hint
	_draw_text("↑ ↓  Navigate   ENTER  Confirm   SPACE  Start", Vector2(cx, vp.y - 30), 12, COLOR_LABEL, true)

func _draw_tag(text: String, pos: Vector2, col: Color) -> void:
	var tw = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_rect(Rect2(pos.x - tw / 2 - 6, pos.y - 10, tw + 12, 20), Color(col.r, col.g, col.b, 0.2))
	_draw_text(text, pos + Vector2(0, 4), 11, col, true)

func _draw_text(text: String, pos: Vector2, size: int, col: Color, centered: bool) -> void:
	if centered:
		var w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(font, pos - Vector2(w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
	else:
		draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _draw_shadow_text(text: String, pos: Vector2, size: int, col: Color, centered: bool) -> void:
	_draw_text(text, pos + Vector2(2, 3), size, Color(0, 0, 0, 0.5), centered)
	_draw_text(text, pos, size, col, centered)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hover_index = -1
		for i in range(button_rects.size()):
			if button_rects[i].has_point(event.position):
				hover_index = i

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in range(button_rects.size()):
			if button_rects[i].has_point(event.position):
				selected_option = i

		if start_rect.has_point(event.position):
			_start_game()

	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_UP:
				selected_option = max(0, selected_option - 1)
			KEY_DOWN:
				selected_option = min(OPTIONS.size() - 1, selected_option + 1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_start_game()

func _start_game() -> void:
	var opt = OPTIONS[selected_option]
	# Load game scene and pass AI config
	var game_scene = load("res://scenes/Game.tscn").instantiate()
	game_scene.ai_a_type = opt["a"]
	game_scene.ai_b_type = opt["b"]
	get_tree().root.add_child(game_scene)
	get_tree().current_scene = game_scene
	queue_free()
