# Toggle all [EventDebug] route/event/shop/combat-spawn logs in the terminal.
class_name EventDebug
extends Object

## Set to false to silence every [EventDebug] line (no code changes elsewhere).
const ENABLED: bool = true


static func log(section: String, message: String, detail: Variant = null) -> void:
	if not ENABLED:
		return
	if detail == null:
		print("[EventDebug][%s] %s" % [section, message])
	else:
		# Compact one line; use str() for Dict/Array.
		print("[EventDebug][%s] %s | %s" % [section, message, detail])
