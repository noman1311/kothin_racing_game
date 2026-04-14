extends RefCounted
class_name MonteCarloAI

const SIMULATIONS: int = 200
const MAX_ROLLOUT_DEPTH: int = 30
const UCB_C: float = 1.414  # Exploration constant

class MCTSNode:
	var state: GameState
	var parent: MCTSNode
	var action_taken: int = -1
	var children: Array = []
	var untried_actions: Array = []
	var visits: int = 0
	var wins: float = 0.0
	var player_who_moved: int = -1  # Which player took the action to reach this node

	func _init(s: GameState, par: MCTSNode = null, act: int = -1, player: int = -1):
		state = s
		parent = par
		action_taken = act
		player_who_moved = player
		untried_actions = s.get_legal_actions(s.current_turn)

	func is_fully_expanded() -> bool:
		return untried_actions.is_empty()

	func best_child(c: float) -> MCTSNode:
		var best: MCTSNode = null
		var best_ucb: float = -INF
		for child in children:
			var ucb: float
			if child.visits == 0:
				ucb = INF
			else:
				ucb = (child.wins / child.visits) + c * sqrt(log(visits) / child.visits)
			if ucb > best_ucb:
				best_ucb = ucb
				best = child
		return best

	func most_visited_child() -> MCTSNode:
		var best: MCTSNode = null
		var most: int = -1
		for child in children:
			if child.visits > most:
				most = child.visits
				best = child
		return best

func choose_action(state: GameState, player_index: int) -> int:
	var legal = state.get_legal_actions(player_index)
	if legal.is_empty():
		return GameState.Action.MOVE

	if legal.size() == 1:
		return legal[0]

	# Ensure the MCTS root starts from the correct player's turn so the first
	# expansions are this player's actions, not the opponent's.
	var working_state: GameState = state if state.current_turn == player_index \
		else state.with_current_turn(player_index)

	var root = MCTSNode.new(working_state, null, -1, -1)

	for _i in range(SIMULATIONS):
		var node = root

		# 1. SELECTION
		while not node.state.is_terminal() and node.is_fully_expanded():
			node = node.best_child(UCB_C)

		# 2. EXPANSION
		if not node.state.is_terminal() and not node.is_fully_expanded():
			var action = node.untried_actions.pop_back()
			var next_state = node.state.apply_action(node.state.current_turn, action)
			var child = MCTSNode.new(next_state, node, action, node.state.current_turn)
			node.children.append(child)
			node = child

		# 3. SIMULATION (rollout)
		var result = _rollout(node.state, player_index)

		# 4. BACKPROPAGATION
		_backpropagate(node, result, player_index)

	# Pick best child by most visits
	var best_child = root.most_visited_child()
	if best_child == null:
		return legal[0]
	return best_child.action_taken

func _rollout(state: GameState, perspective_player: int) -> float:
	var sim_state = state.duplicate_state()
	var depth = 0

	while not sim_state.is_terminal() and depth < MAX_ROLLOUT_DEPTH:
		var legal = sim_state.get_legal_actions(sim_state.current_turn)
		if legal.is_empty():
			break
		# Random policy
		var action = legal[randi() % legal.size()]
		sim_state = sim_state.apply_action(sim_state.current_turn, action)
		depth += 1

	return _get_result(sim_state, perspective_player)

func _get_result(state: GameState, perspective_player: int) -> float:
	var winner = state.get_winner()
	if winner == perspective_player:
		return 1.0
	elif winner == -1:
		return 0.5
	else:
		return 0.0

func _backpropagate(node: MCTSNode, result: float, perspective_player: int) -> void:
	var current = node
	while current != null:
		current.visits += 1
		if current.player_who_moved == perspective_player:
			current.wins += result
		else:
			current.wins += (1.0 - result)
		current = current.parent
