extends Node

const ACT_BASE_REWARD := {
	1: 25,
	2: 50,
	3: 85,
}

const VICTORY_BONUS := 80

var total_damage_dealt: int = 0
var total_hp_healed: int = 0
var enemies_killed: int = 0
var furthest_act: int = 1
var furthest_stage: int = 1
var ingame_gold_earned: int = 0

var _coin_payout_claimed: bool = false
var _revive_used: bool = false


func reset_for_new_run() -> void:
	total_damage_dealt = 0
	total_hp_healed = 0
	enemies_killed = 0
	furthest_act = 1
	furthest_stage = 1
	ingame_gold_earned = 0
	_coin_payout_claimed = false
	_revive_used = false


func record_damage_dealt(amount: int) -> void:
	if amount > 0:
		total_damage_dealt += amount


func record_healed(amount: int) -> void:
	if amount > 0:
		total_hp_healed += amount


func record_enemy_kill() -> void:
	enemies_killed += 1


func record_gold_gain(amount: int) -> void:
	if amount > 0:
		ingame_gold_earned += amount


func update_progress(act: int, stage: int) -> void:
	if act > furthest_act:
		furthest_act = act
		furthest_stage = stage
		return
	if act == furthest_act:
		furthest_stage = maxi(furthest_stage, stage)


func can_consume_revive() -> bool:
	if _revive_used:
		return false
	_revive_used = true
	return true


func has_claimed_coin_payout() -> bool:
	return _coin_payout_claimed


func build_coin_award(is_victory: bool) -> int:
	var base: int = int(ACT_BASE_REWARD.get(furthest_act, 25))
	var from_kills: int = enemies_killed * 2
	var from_damage: int = int(floor(float(total_damage_dealt) / 100.0))
	var subtotal: int = base + from_kills + from_damage
	if is_victory:
		subtotal += VICTORY_BONUS

	var run_cfg: Node = get_node_or_null("/root/RunConfig")
	var mult: float = float(run_cfg.call("get_coin_multiplier")) if run_cfg and run_cfg.has_method("get_coin_multiplier") else 1.0
	var total: int = int(floor(float(subtotal) * mult))

	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("get_coin_multiplier_bonus"):
		var boon_mult: float = 1.0 + float(meta.call("get_coin_multiplier_bonus"))
		total = int(floor(float(total) * boon_mult))
	return maxi(total, 0)


func finalize_coin_payout(is_victory: bool) -> int:
	if _coin_payout_claimed:
		return 0
	var coins: int = build_coin_award(is_victory)
	_coin_payout_claimed = true
	var meta: Node = get_node_or_null("/root/MetaProgression")
	if meta and meta.has_method("add_coins"):
		meta.add_coins(coins)
	return coins


func get_recap_dict() -> Dictionary:
	return {
		"total_damage_dealt": total_damage_dealt,
		"total_hp_healed": total_hp_healed,
		"enemies_killed": enemies_killed,
		"furthest_act": furthest_act,
		"furthest_stage": furthest_stage,
		"ingame_gold_earned": ingame_gold_earned,
	}
