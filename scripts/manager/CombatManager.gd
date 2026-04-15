class_name CombatManager
extends Node

signal player_turn_started
signal enemy_turn_started
signal combat_ended(player_won: bool)
signal log_message(text: String)
signal action_banner(text: String)
signal entities_updated
signal player_skill_animation(skill_name: String, target)
signal player_block_animation

const PLAYER_ATTACK_VISUAL_LEAD_SEC := 0.85

enum State { AWAITING_PLAYER, PROCESSING, ENEMY_TURN, WIN, LOSE }

var state: State = State.AWAITING_PLAYER
var player
var enemies: Array = []
var player_blocking: bool = false
var turn_number: int = 0

func setup(p, enemy_array: Array) -> void:
	player = p
	enemies = enemy_array
	player.entity_died.connect(_on_player_died)
	for e in enemies:
		e.entity_died.connect(_check_win_condition)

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

	var total_dmg = 0
	for _i in range(skill.hit_count):
		var raw = int(player.stats.get_damage() * skill.damage_multiplier * player.get_outgoing_multiplier())
		var dealt = target.take_damage(raw)
		total_dmg += dealt

	log_message.emit("You use %s on %s → %d damage!" % [skill.skill_name, target.entity_name, total_dmg])
	action_banner.emit(skill.skill_name)
	player_skill_animation.emit(skill.skill_name, target)
	await get_tree().create_timer(PLAYER_ATTACK_VISUAL_LEAD_SEC).timeout
	_try_apply_effect(skill, target)
	entities_updated.emit()

	if state == State.WIN or state == State.LOSE:
		return
	_begin_enemy_turn()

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

		var raw = int(enemy.stats.get_damage() * skill.damage_multiplier * enemy.get_outgoing_multiplier())
		if player_blocking:
			raw = maxi(1, int(raw * 0.5))
		var dealt = player.take_damage(raw)

		if player_blocking:
			log_message.emit("%s uses %s → %d damage! (Blocked!)" % [enemy.entity_name, skill.skill_name, dealt])
		else:
			log_message.emit("%s uses %s → %d damage!" % [enemy.entity_name, skill.skill_name, dealt])
		action_banner.emit(skill.skill_name)

		_try_apply_effect(skill, player)
		entities_updated.emit()

		if not player.is_alive():
			return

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
