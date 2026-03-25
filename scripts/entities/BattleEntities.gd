class_name BattleEntity
extends Node

signal hp_changed(new_hp: int, max_hp: int)
signal stamina_changed(new_stamina: int, max_stamina: int)
signal entity_died
signal status_effect_applied(effect_name: String)
signal status_effect_expired(effect_name: String)

@export var entity_name: String = "Entity"
@export var stats: CharacterStats

var current_hp: int
var current_stamina: int
var status_effects: Array[StatusEffect] = []

func setup() -> void:
	current_hp = stats.get_max_hp()
	current_stamina = 0

func gain_stamina() -> void:
	current_stamina = mini(current_stamina + 1, stats.max_stamina)
	stamina_changed.emit(current_stamina, stats.max_stamina)

# Returns actual damage dealt after block calculation
func take_damage(raw_amount: int) -> int:
	var final_dmg = raw_amount
	if randf() < stats.block_chance:
		final_dmg = int(final_dmg * (1.0 - stats.get_block_damage_reduction()))
		final_dmg = maxi(final_dmg, 1)

	current_hp = maxi(0, current_hp - final_dmg)
	hp_changed.emit(current_hp, stats.get_max_hp())

	if current_hp <= 0:
		entity_died.emit()

	return final_dmg

func heal(amount: int) -> void:
	current_hp = mini(current_hp + amount, stats.get_max_hp())
	hp_changed.emit(current_hp, stats.get_max_hp())

func spend_stamina(amount: int) -> void:
	current_stamina = maxi(0, current_stamina - amount)
	stamina_changed.emit(current_stamina, stats.max_stamina)

func apply_status(new_effect: StatusEffect) -> void:
	# Refresh instead of stacking same type
	for existing in status_effects:
		if existing.type == new_effect.type:
			existing.duration = new_effect.duration
			return
	status_effects.append(new_effect)
	status_effect_applied.emit(new_effect.get_display_name())

# Call at start of entity's turn — returns log messages
func process_status_effects() -> Array[String]:
	var messages: Array[String] = []
	var to_remove: Array[StatusEffect] = []

	for effect in status_effects:
		match effect.type:
			0:  # BLEED
				var dmg = maxi(1, int(stats.get_damage() * effect.value))
				take_damage(dmg)
				messages.append("%s bleeds for %d damage." % [entity_name, dmg])
			1:  # STUN
				messages.append("%s is stunned." % entity_name)
			2:  # WEAKEN
				messages.append("%s is weakened." % entity_name)
		effect.tick()
		if effect.is_expired():
			to_remove.append(effect)

	for e in to_remove:
		status_effects.erase(e)
		status_effect_expired.emit(e.get_display_name())

	return messages

func is_stunned() -> bool:
	for e in status_effects:
		if e.type == 1:  # STUN = 1
			return true
	return false

# Outgoing damage multiplier from WEAKEN debuff on self
func get_outgoing_multiplier() -> float:
	var mult = 1.0
	for e in status_effects:
		if e.type == StatusEffect.Type.WEAKEN:
			mult *= (1.0 - e.value)
	return mult

func is_alive() -> bool:
	return current_hp > 0
