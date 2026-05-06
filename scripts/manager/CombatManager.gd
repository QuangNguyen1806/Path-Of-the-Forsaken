class_name CombatManager
extends Node

signal player_turn_started
signal enemy_turn_started
signal combat_ended(player_won: bool)
signal log_message(text: String)
signal action_banner(text: String)
signal entities_updated
signal player_skill_animation(skill_name: String, target)
signal enemy_skill_animation(skill_name: String, enemy)
signal ally_skill_animation(skill_name: String, ally, target)
signal player_block_animation
signal summon_requested(kind: String)
signal ally_turn_started(ally)
signal ally_turn_ended

const PLAYER_ATTACK_VISUAL_LEAD_SEC := 0.85
const ENEMY_ATTACK_VISUAL_LEAD_SEC := 0.36
const ALLY_ATTACK_VISUAL_LEAD_SEC := 0.36

enum State { AWAITING_PLAYER, PROCESSING, ENEMY_TURN, AWAITING_ALLY, WIN, LOSE }

var state: State = State.AWAITING_PLAYER
var player
var enemies: Array = []
var ally
var player_blocking: bool = false
var turn_number: int = 0

func setup(p, enemy_array: Array) -> void:
	player = p
	enemies = enemy_array
	player.entity_died.connect(_on_player_died)
	for e in enemies:
		e.entity_died.connect(_check_win_condition)


func set_ally(new_ally) -> void:
	ally = new_ally

func start_combat() -> void:
	turn_number = 0
	log_message.emit("=== Battle Start! ===")
	_begin_player_turn()

func get_alive_enemies() -> Array:
	return enemies.filter(func(e): return e.is_alive())

# --- PLAYER ACTIONS ---

func player_execute_skill(skill, target) -> void:
	if state != State.AWAITING_PLAYER:
		return
	if not skill.can_use(player.get("current_stamina")):
		log_message.emit("Not enough stamina for %s." % skill.skill_name)
		return

	state = State.PROCESSING
	player.spend_stamina(skill.stamina_cost)
	skill.on_use()
	if skill.skill_name == "Summon Servant" or skill.skill_name == "Summon Prospective Knight":
		var kind := "prospective_knight" if skill.skill_name == "Summon Prospective Knight" else "servant"
		log_message.emit("You use %s." % skill.skill_name)
		action_banner.emit(skill.skill_name)
		summon_requested.emit(kind)
		entities_updated.emit()
		_begin_enemy_turn()
		return

	var total_dmg = 0
	for _i in range(skill.hit_count):
		var raw = int(player.stats.get_damage() * skill.damage_multiplier * player.get_outgoing_multiplier())
		var dealt = target.take_damage(raw)
		total_dmg += dealt

	log_message.emit(
		"You attacked %s with %s for %d damage." % [target.entity_name, skill.skill_name, total_dmg]
	)
	action_banner.emit(skill.skill_name)
	player_skill_animation.emit(skill.skill_name, target)
	await get_tree().create_timer(PLAYER_ATTACK_VISUAL_LEAD_SEC).timeout
	_try_apply_effect(skill, target)
	entities_updated.emit()

	if state == State.WIN or state == State.LOSE:
		return
	_begin_enemy_turn()


func ally_execute_skill(skill, target) -> void:
	if state != State.AWAITING_ALLY or ally == null:
		return
	if not skill.can_use(ally.get("current_stamina")):
		log_message.emit("%s lacks stamina for %s." % [ally.entity_name, skill.skill_name])
		return
	state = State.PROCESSING
	ally.spend_stamina(skill.stamina_cost)
	skill.on_use()
	action_banner.emit(skill.skill_name)
	ally_skill_animation.emit(skill.skill_name, ally, target)
	await get_tree().create_timer(ALLY_ATTACK_VISUAL_LEAD_SEC).timeout

	var total_dmg := 0
	for _i in range(skill.hit_count):
		var raw = int(ally.stats.get_damage() * skill.damage_multiplier * ally.get_outgoing_multiplier())
		var dealt = target.take_damage(raw)
		total_dmg += dealt
	log_message.emit("%s used %s on %s for %d damage." % [ally.entity_name, skill.skill_name, target.entity_name, total_dmg])
	entities_updated.emit()
	if state == State.WIN or state == State.LOSE:
		return
	ally_turn_ended.emit()
	_begin_player_turn()

func player_use_focus() -> void:
	if state != State.AWAITING_PLAYER:
		return
	player.gain_stamina()
	log_message.emit("You focus... (+1 Stamina)")
	action_banner.emit("Focus")
	entities_updated.emit()
	_begin_enemy_turn()

func player_use_block() -> void:
	if state != State.AWAITING_PLAYER:
		return
	player_blocking = true
	log_message.emit("You raise your shield! (50% damage reduction this turn)")
	action_banner.emit("Block")
	player_block_animation.emit()
	entities_updated.emit()
	_begin_enemy_turn()


func player_use_consumable_item(item: ItemData, run_inventory: Node) -> bool:
	if state != State.AWAITING_PLAYER or item == null or not item.is_consumable():
		EventDebug.log("CombatItem", "use consumable blocked", {"state": state, "item": item})
		return false
	if not run_inventory.call("remove_item", item.item_id, 1):
		EventDebug.log("CombatItem", "remove_item failed", item.item_id)
		return false
	var max_hp: int = player.stats.get_max_hp()
	var amt: int = item.heal_flat + int(round(float(max_hp) * item.heal_percent_of_max))
	if amt <= 0:
		amt = 1
	player.heal(amt)
	EventDebug.log(
		"CombatItem",
		"used consumable",
		{
			"item_id": item.item_id,
			"heal_amount": amt,
			"hp_after": player.current_hp,
			"max_hp": max_hp,
		}
	)
	log_message.emit("You use %s (+%d HP)." % [item.display_name, amt])
	action_banner.emit("Item: %s" % item.display_name)
	entities_updated.emit()
	_begin_enemy_turn()
	return true

# --- TURN FLOW ---

func _begin_player_turn() -> void:
	turn_number += 1
	state = State.AWAITING_PLAYER
	player_blocking = false

	player.gain_stamina()
	var msgs = player.process_status_effects()
	for m in msgs: log_message.emit(m)

	if not player.is_alive():
		return

	player.tick_all_cooldowns()
	entities_updated.emit()
	log_message.emit("Turn %d — Your move." % turn_number)
	player_turn_started.emit()

func _begin_enemy_turn() -> void:
	state = State.ENEMY_TURN
	enemy_turn_started.emit()

	for enemy in enemies:
		if not enemy.is_alive():
			continue

		enemy.gain_stamina()

		if enemy.is_stunned():
			log_message.emit("%s is stunned — loses their turn!" % enemy.entity_name)
			var stun_msgs = enemy.process_status_effects()
			for m in stun_msgs: log_message.emit(m)
			enemy.tick_all_cooldowns()
			entities_updated.emit()
			continue

		var msgs = enemy.process_status_effects()
		for m in msgs: log_message.emit(m)

		if not enemy.is_alive():
			continue

		enemy.tick_all_cooldowns()

		var skill = enemy.choose_skill()
		if skill == null:
			log_message.emit("%s skips — no stamina." % enemy.entity_name)
			continue

		enemy.spend_stamina(skill.stamina_cost)
		skill.on_use()

		action_banner.emit(skill.skill_name)
		enemy_skill_animation.emit(skill.skill_name, enemy)
		await get_tree().create_timer(ENEMY_ATTACK_VISUAL_LEAD_SEC).timeout

		var target = _pick_enemy_target()
		var raw = int(enemy.stats.get_damage() * skill.damage_multiplier * enemy.get_outgoing_multiplier())
		if target == player and player_blocking:
			raw = maxi(1, int(raw * 0.5))
		var dealt = target.take_damage(raw)

		if target == player and player_blocking:
			log_message.emit(
				"%s used %s on you for %d damage (blocked — half)." % [enemy.entity_name, skill.skill_name, dealt]
			)
		elif target == player:
			log_message.emit("%s used %s on you for %d damage." % [enemy.entity_name, skill.skill_name, dealt])
		else:
			log_message.emit("%s used %s on %s for %d damage." % [enemy.entity_name, skill.skill_name, target.entity_name, dealt])

		_try_apply_effect(skill, target)
		entities_updated.emit()

		if not player.is_alive():
			return

	if ally != null and ally.is_alive():
		_begin_ally_turn()
	else:
		_begin_player_turn()

# --- HELPERS ---

func _try_apply_effect(skill, target) -> void:
	var etype = skill.get("effect_type")
	if etype == null or etype == 0:
		return
	var effect = StatusEffect.new()
	effect.duration = skill.get("effect_duration")
	effect.value    = skill.get("effect_value")
	effect.type     = etype - 1  # BLEED=1→0, STUN=2→1, WEAKEN=3→2
	target.apply_status(effect)
	log_message.emit("%s is now %s!" % [target.entity_name, effect.get_display_name()])


func _pick_enemy_target():
	if ally != null and ally.is_alive() and randi() % 2 == 0:
		return ally
	return player


func _begin_ally_turn() -> void:
	if ally == null or not ally.is_alive():
		_begin_player_turn()
		return
	state = State.AWAITING_ALLY
	ally.gain_stamina()
	var msgs = ally.process_status_effects()
	for m in msgs: log_message.emit(m)
	ally.tick_all_cooldowns()
	entities_updated.emit()
	log_message.emit("%s's move." % ally.entity_name)
	ally_turn_started.emit(ally)

func _check_win_condition() -> void:
	entities_updated.emit()
	if get_alive_enemies().is_empty():
		state = State.WIN
		log_message.emit("All enemies defeated!")
		combat_ended.emit(true)

func _on_player_died() -> void:
	state = State.LOSE
	log_message.emit("You have fallen...")
	combat_ended.emit(false)
