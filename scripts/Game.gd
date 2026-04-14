extends Node2D

# --- Enums ---
enum AIType { MINIMAX, MONTECARLO }

# --- Config (set before starting) ---
var ai_a_type: AIType = AIType.MINIMAX
var ai_b_type: AIType = AIType.MONTECARLO

# --- Game state ---
var game_state: GameState
var minimax_ai: MiniMaxAI
var montecarlo_ai: MonteCarloAI

var is_thinking: bool = false
var game_over: bool = false
var round_number: int = 0

# --- Turn animation ---
var action_phase: bool = false
var pending_action_a: int = -1
var pending_action_b: int = -1
var show_action_timer: float = 0.0
const ACTION_DISPLAY_TIME: float = 1.8

# --- Visual positions ---
var bike_a_x: float = 0.0
var bike_b_x: float = 0.0
var target_a_x: float = 0.0
var target_b_x: float = 0.0
const TRACK_Y: float = 300.0
const TRACK_LEFT: float = 60.0
const TRACK_RIGHT: float = 860.0
const TRACK_VISUAL_LENGTH: float = TRACK_RIGHT - TRACK_LEFT

# --- Log ---
var log_lines: Array = []
const MAX_LOG: int = 12

# --- Colors ---
const COLOR_BG = Color(0.07, 0.07, 0.12)
const COLOR_TRACK = Color(0.18, 0.18, 0.25)
const COLOR_ROAD = Color(0.22, 0.22, 0.30)
const COLOR_FINISH = Color(1.0, 0.85, 0.0)
const COLOR_BIKE_A = Color(0.2, 0.7, 1.0)
const COLOR_BIKE_B = Color(1.0, 0.35, 0.2)
const COLOR_TEXT = Color(0.9, 0.9, 0.95)
const COLOR_LABEL = Color(0.6, 0.6, 0.75)
const COLOR_PANEL = Color(0.12, 0.12, 0.20, 0.9)
const COLOR_ATTACK = Color(1.0, 0.3, 0.2)
const COLOR_DODGE  = Color(0.3, 0.8, 0.3)
const COLOR_NITRO  = Color(1.0, 0.8, 0.0)
const COLOR_MOVE   = Color(0.6, 0.6, 0.8)

var font: Font

func _ready():
	font = ThemeDB.fallback_font
	game_state = GameState.new()
	minimax_ai = MiniMaxAI.new()
	montecarlo_ai = MonteCarloAI.new()
	bike_a_x = TRACK_LEFT
	bike_b_x = TRACK_LEFT
	_log("=== AI BIKE RACE STARTED ===")
	_log("Bike A: %s  |  Bike B: %s" % [_ai_name(ai_a_type), _ai_name(ai_b_type)])
	_schedule_ai_turn()

func _ai_name(t: AIType) -> String:
	return "MiniMax" if t == AIType.MINIMAX else "Monte Carlo"

func _log(msg: String) -> void:
	log_lines.append(msg)
	if log_lines.size() > MAX_LOG:
		log_lines.pop_front()

func _schedule_ai_turn() -> void:
	if game_over:
		return
	is_thinking = true
	# Use call_deferred to avoid freezing
	call_deferred("_run_ai_turn")

func _run_ai_turn() -> void:
	if game_over:
		return

	round_number += 1
	_log("--- Round %d ---" % round_number)

	# AI A decides
	var action_a = _get_ai_action(ai_a_type, game_state, 0)

	# AI B decides from the same state (simultaneous decision)
	var action_b = _get_ai_action(ai_b_type, game_state, 1)

	pending_action_a = action_a
	pending_action_b = action_b

	_log("Bike A (%s): %s" % [_ai_name(ai_a_type), game_state.action_name(action_a)])
	_log("Bike B (%s): %s" % [_ai_name(ai_b_type), game_state.action_name(action_b)])

	# Apply A's action (sets current_turn to 1)
	var mid_state = game_state.apply_action(0, action_a)
	# Apply B's action (sets current_turn back to 0 and advances round)
	game_state = mid_state.apply_action(1, action_b)

	action_phase = true
	show_action_timer = ACTION_DISPLAY_TIME
	is_thinking = false

	# Update target visual positions
	target_a_x = TRACK_LEFT + (game_state.position_a / GameState.FINISH_LINE) * TRACK_VISUAL_LENGTH
	target_b_x = TRACK_LEFT + (game_state.position_b / GameState.FINISH_LINE) * TRACK_VISUAL_LENGTH
	target_a_x = clamp(target_a_x, TRACK_LEFT, TRACK_RIGHT)
	target_b_x = clamp(target_b_x, TRACK_LEFT, TRACK_RIGHT)

	if game_state.is_terminal():
		var winner = game_state.get_winner()
		if winner == 0:
			_log("🏆 BIKE A WINS!")
		elif winner == 1:
			_log("🏆 BIKE B WINS!")
		else:
			_log("🤝 IT'S A DRAW!")
		game_over = true

func _get_ai_action(ai_type: AIType, state: GameState, player: int) -> int:
	match ai_type:
		AIType.MINIMAX:
			return minimax_ai.choose_action(state, player)
		AIType.MONTECARLO:
			return montecarlo_ai.choose_action(state, player)
	return GameState.Action.MOVE

func _process(delta: float) -> void:
	# Animate bike positions
	bike_a_x = lerp(bike_a_x, target_a_x, delta * 4.0)
	bike_b_x = lerp(bike_b_x, target_b_x, delta * 4.0)

	if action_phase:
		show_action_timer -= delta
		if show_action_timer <= 0.0:
			action_phase = false
			pending_action_a = -1
			pending_action_b = -1
			if not game_over:
				_schedule_ai_turn()

	queue_redraw()

func _draw() -> void:
	var vp = get_viewport_rect().size

	# Background
	draw_rect(Rect2(Vector2.ZERO, vp), COLOR_BG)

	# Title bar
	draw_rect(Rect2(0, 0, vp.x, 50), Color(0.1, 0.1, 0.18))
	_draw_text("🏍  AI BIKE RACING — %s  vs  %s" % [_ai_name(ai_a_type), _ai_name(ai_b_type)],
		Vector2(vp.x / 2, 28), 20, COLOR_TEXT, true)

	# Track background
	draw_rect(Rect2(TRACK_LEFT - 10, TRACK_Y - 40, TRACK_VISUAL_LENGTH + 20, 80), COLOR_TRACK)
	draw_rect(Rect2(TRACK_LEFT - 10, TRACK_Y - 20, TRACK_VISUAL_LENGTH + 20, 40), COLOR_ROAD)

	# Road markings (dashed center line)
	var dash_count = 20
	var dash_len = TRACK_VISUAL_LENGTH / (dash_count * 2)
	for i in range(dash_count):
		var dx = TRACK_LEFT + i * dash_len * 2
		draw_rect(Rect2(dx, TRACK_Y - 2, dash_len, 4), Color(1, 1, 0.5, 0.4))

	# Finish line
	var finish_x = TRACK_RIGHT
	_draw_checkered_flag(finish_x, TRACK_Y - 38, 14, 76)
	_draw_text("FINISH", Vector2(finish_x, TRACK_Y + 52), 13, COLOR_FINISH, true)

	# Draw bikes
	_draw_bike(Vector2(bike_a_x, TRACK_Y - 14), COLOR_BIKE_A, "A")
	_draw_bike(Vector2(bike_b_x, TRACK_Y + 14), COLOR_BIKE_B, "B")

	# Stats panels
	_draw_stats_panel_a(Vector2(20, 90))
	_draw_stats_panel_b(Vector2(vp.x - 220, 90))

	# Progress bars
	_draw_progress_bar(Vector2(TRACK_LEFT, TRACK_Y + 55), game_state.position_a, COLOR_BIKE_A, "A")
	_draw_progress_bar(Vector2(TRACK_LEFT, TRACK_Y + 75), game_state.position_b, COLOR_BIKE_B, "B")

	# Action display
	if action_phase and pending_action_a >= 0:
		_draw_action_bubble(Vector2(bike_a_x, TRACK_Y - 55), pending_action_a, COLOR_BIKE_A)
		_draw_action_bubble(Vector2(bike_b_x, TRACK_Y + 55), pending_action_b, COLOR_BIKE_B)

	# Log panel
	_draw_log_panel(Vector2(vp.x / 2 - 200, vp.y - 200))

	# Thinking indicator
	if is_thinking:
		_draw_text("⏳ AI thinking...", Vector2(vp.x / 2, TRACK_Y + 110), 16, Color(1, 0.9, 0.3), true)

	# Game over overlay
	if game_over:
		_draw_game_over_overlay(vp)

func _draw_bike(pos: Vector2, col: Color, label: String) -> void:
	# Shadow (polygon ellipse — compatible with Godot 4.2+)
	var shadow_pts := PackedVector2Array()
	for i in range(16):
		var a := i * TAU / 16.0
		shadow_pts.append(Vector2(pos.x + cos(a) * 22.0, pos.y + 10.0 + sin(a) * 6.0))
	draw_polygon(shadow_pts, PackedColorArray([Color(0, 0, 0, 0.35)]))
	# Body
	draw_rect(Rect2(pos.x - 20, pos.y - 8, 40, 14), col)
	# Windshield
	draw_rect(Rect2(pos.x + 6, pos.y - 14, 12, 10), Color(col.r, col.g, col.b, 0.6))
	# Wheels
	draw_circle(Vector2(pos.x - 14, pos.y + 8), 9, Color(0.15, 0.15, 0.15))
	draw_circle(Vector2(pos.x + 14, pos.y + 8), 9, Color(0.15, 0.15, 0.15))
	draw_circle(Vector2(pos.x - 14, pos.y + 8), 5, Color(0.4, 0.4, 0.4))
	draw_circle(Vector2(pos.x + 14, pos.y + 8), 5, Color(0.4, 0.4, 0.4))
	# Label
	_draw_text(label, Vector2(pos.x, pos.y - 2), 14, Color(0.05, 0.05, 0.05), true)

func _draw_checkered_flag(x: float, y: float, w: float, h: float) -> void:
	var cell = 10
	var cols = int(w / cell)
	var rows = int(h / cell)
	for r in range(rows):
		for c in range(cols):
			var is_white = (r + c) % 2 == 0
			var fc = Color.WHITE if is_white else Color.BLACK
			draw_rect(Rect2(x + c * cell, y + r * cell, cell, cell), fc)

func _draw_stats_panel_a(pos: Vector2) -> void:
	draw_rect(Rect2(pos, Vector2(200, 160)), COLOR_PANEL)
	draw_rect(Rect2(pos, Vector2(200, 30)), COLOR_BIKE_A * 0.7)
	_draw_text("BIKE A  (%s)" % _ai_name(ai_a_type), pos + Vector2(100, 18), 13, COLOR_TEXT, true)
	var y = pos.y + 44
	_stat_line("Position", "%.1f / %d" % [game_state.position_a, GameState.FINISH_LINE], pos.x + 14, y, COLOR_BIKE_A)
	_stat_line("Speed",    "%.1f" % game_state.speed_a, pos.x + 14, y + 24, COLOR_BIKE_A)
	_stat_line("Nitro",    "%d" % game_state.nitro_a + " /" + str(GameState.MAX_NITRO), pos.x + 14, y + 48, COLOR_NITRO)
	_stat_line("Shield",   "YES" if game_state.is_a_defending else "NO", pos.x + 14, y + 72,
		COLOR_DODGE if game_state.is_a_defending else COLOR_LABEL)
	_stat_line("Slowed",   "%d turns" % game_state.a_slowed_turns if game_state.a_slowed_turns > 0 else "No",
		pos.x + 14, y + 96, COLOR_ATTACK if game_state.a_slowed_turns > 0 else COLOR_LABEL)

func _draw_stats_panel_b(pos: Vector2) -> void:
	draw_rect(Rect2(pos, Vector2(200, 160)), COLOR_PANEL)
	draw_rect(Rect2(pos, Vector2(200, 30)), COLOR_BIKE_B * 0.7)
	_draw_text("BIKE B  (%s)" % _ai_name(ai_b_type), pos + Vector2(100, 18), 13, COLOR_TEXT, true)
	var y = pos.y + 44
	_stat_line("Position", "%.1f / %d" % [game_state.position_b, GameState.FINISH_LINE], pos.x + 14, y, COLOR_BIKE_B)
	_stat_line("Speed",    "%.1f" % game_state.speed_b, pos.x + 14, y + 24, COLOR_BIKE_B)
	_stat_line("Nitro",    "%d" % game_state.nitro_b + " /" + str(GameState.MAX_NITRO), pos.x + 14, y + 48, COLOR_NITRO)
	_stat_line("Shield",   "YES" if game_state.is_b_defending else "NO", pos.x + 14, y + 72,
		COLOR_DODGE if game_state.is_b_defending else COLOR_LABEL)
	_stat_line("Slowed",   "%d turns" % game_state.b_slowed_turns if game_state.b_slowed_turns > 0 else "No",
		pos.x + 14, y + 96, COLOR_ATTACK if game_state.b_slowed_turns > 0 else COLOR_LABEL)

func _stat_line(label: String, value: String, x: float, y: float, val_color: Color) -> void:
	_draw_text(label + ":", Vector2(x, y), 12, COLOR_LABEL, false)
	_draw_text(value, Vector2(x + 90, y), 12, val_color, false)

func _draw_progress_bar(pos: Vector2, val: float, col: Color, label: String) -> void:
	var bar_w = TRACK_VISUAL_LENGTH
	var bar_h = 12.0
	draw_rect(Rect2(pos, Vector2(bar_w, bar_h)), Color(0.15, 0.15, 0.22))
	var fill = clamp(val / GameState.FINISH_LINE, 0.0, 1.0) * bar_w
	draw_rect(Rect2(pos, Vector2(fill, bar_h)), col * 0.85)
	_draw_text(label, pos + Vector2(-20, 9), 10, col, true)

func _draw_action_bubble(pos: Vector2, action: int, col: Color) -> void:
	var aname = GameState.Action.keys()[action]
	var acol: Color
	match action:
		GameState.Action.ATTACK: acol = COLOR_ATTACK
		GameState.Action.DODGE:  acol = COLOR_DODGE
		GameState.Action.NITRO:  acol = COLOR_NITRO
		_:                        acol = COLOR_MOVE

	draw_rect(Rect2(pos.x - 36, pos.y - 14, 72, 26), Color(0, 0, 0, 0.7))
	draw_rect(Rect2(pos.x - 34, pos.y - 12, 68, 22), acol * 0.4)
	_draw_text(aname, pos + Vector2(0, 4), 13, acol, true)

func _draw_log_panel(pos: Vector2) -> void:
	var w = 400.0
	var h = 180.0
	draw_rect(Rect2(pos, Vector2(w, h)), COLOR_PANEL)
	draw_rect(Rect2(pos, Vector2(w, 22)), Color(0.15, 0.15, 0.28))
	_draw_text("BATTLE LOG", pos + Vector2(w / 2, 14), 12, COLOR_LABEL, true)
	var y = pos.y + 32
	var start = max(0, log_lines.size() - MAX_LOG)
	for i in range(start, log_lines.size()):
		var line = log_lines[i]
		var lc = COLOR_TEXT
		if "WINS" in line: lc = COLOR_FINISH
		elif "ATTACK" in line: lc = COLOR_ATTACK
		elif "DODGE" in line: lc = COLOR_DODGE
		elif "NITRO" in line: lc = COLOR_NITRO
		elif "Round" in line: lc = Color(0.7, 0.7, 1.0)
		_draw_text(line, Vector2(pos.x + 10, y), 11, lc, false)
		y += 13

func _draw_game_over_overlay(vp: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vp), Color(0, 0, 0, 0.65))
	var winner = game_state.get_winner()
	var msg: String
	var col: Color
	if winner == 0:
		msg = "🏆  BIKE A WINS!"
		col = COLOR_BIKE_A
	elif winner == 1:
		msg = "🏆  BIKE B WINS!"
		col = COLOR_BIKE_B
	else:
		msg = "🤝  DRAW!"
		col = COLOR_FINISH

	var cx = vp.x / 2
	var cy = vp.y / 2

	draw_rect(Rect2(cx - 260, cy - 90, 520, 180), Color(0.08, 0.08, 0.16))
	draw_rect(Rect2(cx - 258, cy - 88, 516, 4), col)
	draw_rect(Rect2(cx - 258, cy + 86, 516, 4), col)

	_draw_text(msg, Vector2(cx, cy - 30), 40, col, true)
	_draw_text("Round %d  |  A: %.1f  B: %.1f" % [round_number, game_state.position_a, game_state.position_b],
		Vector2(cx, cy + 20), 18, COLOR_TEXT, true)
	_draw_text("Press R to Restart   |   ESC to Menu", Vector2(cx, cy + 55), 15, COLOR_LABEL, true)

func _draw_text(text: String, pos: Vector2, size: int, col: Color, centered: bool) -> void:
	if centered:
		var w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(font, pos - Vector2(w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
	else:
		draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_R:
			_restart()
		elif event.keycode == KEY_ESCAPE:
			get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _restart() -> void:
	game_state = GameState.new()
	bike_a_x = TRACK_LEFT
	bike_b_x = TRACK_LEFT
	target_a_x = TRACK_LEFT
	target_b_x = TRACK_LEFT
	is_thinking = false
	game_over = false
	round_number = 0
	action_phase = false
	pending_action_a = -1
	pending_action_b = -1
	log_lines.clear()
	_log("=== RACE RESTARTED ===")
	_log("Bike A: %s  |  Bike B: %s" % [_ai_name(ai_a_type), _ai_name(ai_b_type)])
	_schedule_ai_turn()
