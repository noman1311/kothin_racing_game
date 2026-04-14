# 🏍 AI Bike Racing Game — Godot 4

A turn-based AI bike racing game inspired by Road Rash, built with **Godot 4**.
Two AI bikes race to the finish line using **MiniMax** and **Monte Carlo Tree Search** algorithms.

---

## 📁 Project Structure

```
bike_race_game/
├── project.godot          ← Godot project config
├── icon.svg               ← App icon
├── scenes/
│   ├── MainMenu.tscn      ← Main menu scene
│   └── Game.tscn          ← Game scene
└── scripts/
    ├── GameState.gd        ← Game logic & state representation
    ├── MiniMaxAI.gd        ← MiniMax with Alpha-Beta Pruning
    ├── MonteCarloAI.gd     ← Monte Carlo Tree Search (MCTS)
    ├── MainMenu.gd         ← Menu UI & algorithm selection
    └── Game.gd             ← Game loop, rendering, animation
```

---

## 🚀 How to Open in Godot

1. **Download Godot 4.2+** from https://godotengine.org/download
   - Use the **Standard** (not .NET/Mono) version

2. **Open the project:**
   - Launch Godot
   - Click **"Import"**
   - Navigate to the `bike_race_game/` folder
   - Select `project.godot`
   - Click **"Import & Edit"**

3. **Run the game:**
   - Press **F5** or click the ▶ Play button in Godot

---

## 🎮 Gameplay

### Main Menu
- Choose one of three AI matchups:
  - **MiniMax vs MiniMax**
  - **MiniMax vs Monte Carlo**
  - **Monte Carlo vs Monte Carlo**
- Navigate with **↑ ↓ arrow keys** or mouse
- Press **ENTER / SPACE** or click **START RACE**

### In-Game
| Key | Action |
|-----|--------|
| `R` | Restart race with same AI config |
| `ESC` | Return to Main Menu |

---

## 🤖 Game Rules

### Track
- Straight race track, **60 units** long
- Both bikes start at position 0
- First to reach position 60 wins

### Actions (each round, both AIs decide simultaneously)
| Action | Condition | Effect |
|--------|-----------|--------|
| **ATTACK** | Must be behind opponent | Slows opponent for 2 turns |
| **DODGE** | Always available | Blocks next attack; slight speed penalty |
| **NITRO** | Limited uses (3 total) | Instant +3 position boost |
| **MOVE** | Always available | Normal movement based on current speed |

### Speed
- Base speed: **2 units/round**
- Dodge reduces speed by **0.5**
- Attack hit reduces speed by **2** (for 2 turns)
- Speed gradually recovers back to base

---

## 🧠 AI Algorithms

### MiniMax (with Alpha-Beta Pruning)
- Searches **4 levels deep** in the game tree
- Maximizes Bike A's advantage, minimizes Bike B's
- Evaluates states based on: position lead, speed, nitro reserve, defense status
- Alpha-beta pruning cuts unnecessary branches for efficiency

### Monte Carlo Tree Search (MCTS)
- Runs **200 simulations** per decision
- Four phases: **Selection → Expansion → Rollout → Backpropagation**
- Uses UCB1 formula for exploration/exploitation balance
- Rollout depth: **30 turns** with random play policy

---

## 🔧 Tuning Parameters

You can tweak these constants in the scripts:

**`GameState.gd`**
```gdscript
const FINISH_LINE: int = 60      # How long the track is
const NITRO_BOOST: int = 3       # Position boost from Nitro
const ATTACK_SLOW: int = 2       # Speed penalty from Attack
const BASE_SPEED: int = 2        # Normal speed per round
const MAX_NITRO: int = 3         # Nitro uses per bike
```

**`MiniMaxAI.gd`**
```gdscript
const MAX_DEPTH: int = 4         # Search depth (higher = smarter but slower)
```

**`MonteCarloAI.gd`**
```gdscript
const SIMULATIONS: int = 200     # Number of MCTS simulations
const MAX_ROLLOUT_DEPTH: int = 30
const UCB_C: float = 1.414       # Exploration constant
```

---

## 🎓 For AI Lab Report

The game demonstrates:
- **Perfect information adversarial games** (both AIs see full state)
- **Game tree search** via MiniMax with alpha-beta pruning
- **Stochastic simulation** via MCTS
- **State representation**: `(pos_A, pos_B, speed_A, speed_B, nitro_A, nitro_B, defending_A, defending_B, slowed_A, slowed_B)`
- **Heuristic evaluation function** combining positional, speed, and resource factors

---

## 📝 Notes

- The game runs **automatically** — you only select the algorithm matchup
- Both AIs think **simultaneously** each round
- The **Battle Log** panel shows each round's decisions
- Stats panels show real-time position, speed, nitro, and status
