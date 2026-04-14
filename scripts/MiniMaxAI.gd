extends RefCounted
class_name MiniMaxAI

const MAX_DEPTH: int = 4

# player_index: 0 = Bike A (maximizer), 1 = Bike B (minimizer)
func choose_action(state: GameState, player_index: int) -> int:
	# Ensure the search starts from the correct player's turn so the tree
	# alternates A→B→A→… correctly regardless of which player we were called for.
	var search_state: GameState = state if state.current_turn == player_index \
		else state.with_current_turn(player_index)

	var legal = search_state.get_legal_actions(player_index)
	if legal.is_empty():
		return GameState.Action.MOVE

	var best_action = legal[0]
	var best_score: float

	if player_index == 0:
		best_score = -INF
		for action in legal:
			var next = search_state.apply_action(player_index, action)
			var score = _minimax(next, MAX_DEPTH - 1, -INF, INF, next.current_turn == 0)
			if score > best_score:
				best_score = score
				best_action = action
	else:
		best_score = INF
		for action in legal:
			var next = search_state.apply_action(player_index, action)
			var score = _minimax(next, MAX_DEPTH - 1, -INF, INF, next.current_turn == 0)
			if score < best_score:
				best_score = score
				best_action = action

	return best_action

# maximizing: true = maximizing player (A), false = minimizing (B)
func _minimax(state: GameState, depth: int, alpha: float, beta: float, maximizing: bool) -> float:
	if depth == 0 or state.is_terminal():
		return state.evaluate()

	var current_player = state.current_turn
	var legal = state.get_legal_actions(current_player)

	if legal.is_empty():
		return state.evaluate()

	if maximizing:
		var value: float = -INF
		for action in legal:
			var next = state.apply_action(current_player, action)
			var child_val = _minimax(next, depth - 1, alpha, beta, next.current_turn == 0)
			value = max(value, child_val)
			alpha = max(alpha, value)
			if beta <= alpha:
				break  # Beta cutoff
		return value
	else:
		var value: float = INF
		for action in legal:
			var next = state.apply_action(current_player, action)
			var child_val = _minimax(next, depth - 1, alpha, beta, next.current_turn == 0)
			value = min(value, child_val)
			beta = min(beta, value)
			if beta <= alpha:
				break  # Alpha cutoff
		return value
