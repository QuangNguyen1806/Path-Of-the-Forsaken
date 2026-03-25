class_name CharacterStats
extends Resource

# Base stats (set in Inspector or .tres files)
@export var max_hp: int = 30
@export var base_damage: int = 7
@export var max_stamina: int = 6
@export var block_chance: float = 0.05       # 5%
@export var block_damage_reduction: float = 0.50  # 50%

# Leveling stats — spend points into these
@export var con: int = 0  # Constitution
@export var str_stat: int = 0  # Strength

# Derived formulas — CON scales HP and block, STR scales damage
func get_max_hp() -> int:
	return max_hp + (con * 5)

func get_damage() -> int:
	return base_damage + (str_stat * 2)

func get_block_damage_reduction() -> float:
	# CON gives a tiny extra BDR boost on top of the base 50%
	return min(block_damage_reduction + (con * 0.02), 0.90)
