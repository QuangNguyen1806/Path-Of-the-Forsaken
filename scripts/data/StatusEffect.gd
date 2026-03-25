class_name StatusEffect
extends RefCounted

enum Type { BLEED, STUN, WEAKEN }

var type: Type
var duration: int
var value: float  # BLEED: % of base dmg per turn | WEAKEN: dmg reduction multiplier

func tick() -> void:
	duration -= 1

func is_expired() -> bool:
	return duration <= 0

func get_display_name() -> String:
	match type:
		Type.BLEED:  return "Bleed"
		Type.STUN:   return "Stun"
		Type.WEAKEN: return "Weaken"
	return "Unknown"
