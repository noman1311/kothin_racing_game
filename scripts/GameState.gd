extends RefCounted
class_name GameState

# Constants
const FINISH_LINE: int = 60
const TRACK_LENGTH: int = 60
const NITRO_BOOST: int = 3
const ATTACK_SLOW: int = 2
const DODGE_SPEED_PENALTY: float = 0.5
const BASE_SPEED: int = 2
const MAX_NITRO: int = 3

# Actions
enum Action { ATTACK, DODGE, NITRO, MOVE }

# State variables
var position_a: float = 0.0
var position_b: float = 0.0
var speed_a: float = BASE_SPEED
var speed_b: float = BASE_SPEED
var nitro_a: int = MAX_NITRO
var nitro_b: int = MAX_NITRO
var is_a_defending: bool = false
var is_b_defending: bool = false
var a_slowed_turns: int = 0
var b_slowed_turns: int = 0
var current_turn: int = 0  # 0 = A, 1 = B
var turn_number: int = 0
var a_wins: bool = false
var b_wins: bool = false

func duplicate_state() -> GameState:
	var s = GameState.new()
	s.position_a = position_a
	s.position_b = position_b
	s.speed_a = speed_a
	s.speed_b = speed_b
	s.nitro_a = nitro_a
	s.nitro_b = nitro_b
	s.is_a_defending = is_a_defending
	s.is_b_defending = is_b_defending
	s.a_slowed_turns = a_slowed_turns
	s.b_slowed_turns = b_slowed_turns
	s.current_turn = current_turn
	s.turn_number = turn_number
	s.a_wins = a_wins
	s.b_wins = b_wins
	return s

func get_legal_actions(player: int) -> Array:
	var actions = []
	var pos_self = position_a if player == 0 else position_b
	var pos_opp = position_b if player == 0 else position_a
	var nitro = nitro_a if player == 0 else nitro_b

	# Attack: can only attack if behind the opponent
	if pos_self < pos_opp:
		actions.append(Action.ATTACK)

	# Dodge: always available
	actions.append(Action.DODGE)

	# Nitro: only if has nitro left
	if nitro > 0:
		actions.append(Action.NITRO)

	# Normal move always available
	actions.append(Action.MOVE)

	return actions

func apply_action(player: int, action: int) -> GameState:
	var new_state = duplicate_state()

	if player == 0:
		_apply_action_for_a(new_state, action)
	else:
		_apply_action_for_b(new_state, action)

	# After both players have acted, advance positions
	if new_state.current_turn == 0:
		new_state._advance_round()

	new_state.turn_number += 1
	return new_state

func _apply_action_for_a(s: GameState, action: int) -> void:
	match action:
		Action.ATTACK:
			if not s.is_b_defending:
				s.b_slowed_turns = 2
				s.speed_b = max(1.0, s.speed_b - ATTACK_SLOW)
			else:
				s.is_b_defending = false  # Defense consumed
		Action.DODGE:
			s.is_a_defending = true
			s.speed_a = max(1.0, s.speed_a - DODGE_SPEED_PENALTY)
		Action.NITRO:
			if s.nitro_a > 0:
				s.position_a += NITRO_BOOST
				s.nitro_a -= 1
		Action.MOVE:
			pass  # Normal move applied in _advance_round
	s.current_turn = 1

func _apply_action_for_b(s: GameState, action: int) -> void:
	match action:
		Action.ATTACK:
			if not s.is_a_defending:
				s.a_slowed_turns = 2
				s.speed_a = max(1.0, s.speed_a - ATTACK_SLOW)
			else:
				s.is_a_defending = false  # Defense consumed
		Action.DODGE:
			s.is_b_defending = true
			s.speed_b = max(1.0, s.speed_b - DODGE_SPEED_PENALTY)
		Action.NITRO:
			if s.nitro_b > 0:
				s.position_b += NITRO_BOOST
				s.nitro_b -= 1
		Action.MOVE:
			pass
	s.current_turn = 0

func _advance_round() -> void:
	# Advance positions
	position_a += speed_a
	position_b += speed_b

	# Recover speed gradually
	if a_slowed_turns > 0:
		a_slowed_turns -= 1
		if a_slowed_turns == 0:
			speed_a = min(BASE_SPEED, speed_a + 1.0)
	else:
		speed_a = min(BASE_SPEED, speed_a + 0.2)

	if b_slowed_turns > 0:
		b_slowed_turns -= 1
		if b_slowed_turns == 0:
			speed_b = min(BASE_SPEED, speed_b + 1.0)
	else:
		speed_b = min(BASE_SPEED, speed_b + 0.2)

	# Check win
	if position_a >= FINISH_LINE and position_b >= FINISH_LINE:
		if position_a > position_b:
			a_wins = true
		else:
			b_wins = true
	elif position_a >= FINISH_LINE:
		a_wins = true
	elif position_b >= FINISH_LINE:
		b_wins = true

func is_terminal() -> bool:
	return a_wins or b_wins or turn_number >= 200

func get_winner() -> int:
	if a_wins:
		return 0
	if b_wins:
		return 1
	# If draw by turns, whoever is ahead wins
	if position_a > position_b:
		return 0
	elif position_b > position_a:
		return 1
	return -1  # True draw

# Heuristic evaluation from perspective of player 0 (Bike A)
# Positive = good for A, Negative = good for B
func evaluate() -> float:
	if a_wins:
		return 1000.0
	if b_wins:
		return -1000.0

	var score: float = 0.0

	# Position advantage
	score += (position_a - position_b) * 5.0

	# Speed advantage
	score += (speed_a - speed_b) * 3.0

	# Nitro reserves
	score += (nitro_a - nitro_b) * 2.0

	# Being defended is good
	if is_a_defending:
		score += 1.0
	if is_b_defending:
		score -= 1.0

	# Being slowed is bad
	score -= a_slowed_turns * 4.0
	score += b_slowed_turns * 4.0

	# Proximity to finish
	score += (FINISH_LINE - position_b) * 0.5
	score -= (FINISH_LINE - position_a) * 0.5

	return score

func action_name(action: int) -> String:
	match action:
		Action.ATTACK: return "ATTACK"
		Action.DODGE:  return "DODGE"
		Action.NITRO:  return "NITRO"
		Action.MOVE:   return "MOVE"
	return "???"

# Returns a copy of this state with current_turn forced to a specific player.
# Used by AI algorithms so they always search from the correct player's perspective.
func with_current_turn(player: int) -> GameState:
	var s = duplicate_state()
	s.current_turn = player
	return s
