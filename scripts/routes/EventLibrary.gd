# Forest route pool and narrative event graphs for EventScene.
class_name EventLibrary
extends Object

const _IMG_CAMP: String = "res://resources/assets/background/bg_camp.jpg"
const _IMG_COMBAT1: String = "res://resources/assets/background/bg_combat_1.png"
const _IMG_SHOP: String = "res://resources/assets/background/bg_shop.png"
const _IMG_POTION_STORE: String = "res://resources/assets/routeimage/PotionStore.png"
const _IMG_INSIDE_POTION_STORE: String = "res://resources/assets/background/InsidePotionStore.png"
const _IMG_MAN_SUIT: String = "res://resources/assets/routeimage/ManInSuit.png"
const _IMG_MAN_PILL: String = "res://resources/assets/routeimage/ManPill.png"
const _IMG_CHEST_FOREST: String = "res://resources/assets/routeimage/ChestForest.png"
const _IMG_CHEST_OPEN: String = "res://resources/assets/routeimage/ChestOpen.png"
const _IMG_KING_FOREST: String = "res://resources/assets/routeimage/KingOfTheForest.png"
const _IMG_FOREST_BANDITS: String = "res://resources/assets/routeimage/ForestBandits.png"
const _IMG_CURSED_RING: String = "res://resources/assets/routeimage/cursed_ring.png"
const _IMG_WITCH_DEBT: String = "res://resources/assets/routeimage/witch_debt.png"
const _IMG_RING_RESOLUTION: String = "res://resources/assets/routeimage/ring_resolution.png"
const _IMG_HAUNTED_BOSS: String = "res://resources/assets/routeimage/haunted_boss.png"
const _IMG_STRANGE_MAN: String = "res://resources/assets/routeimage/strange_man.png"
const _IMG_SWORD_STONE: String = "res://resources/assets/routeimage/swordStone.png"
const _IMG_SWORD_RETRIEVED: String = "res://resources/assets/routeimage/SwordRetreived.png"
const _IMG_LOCKED_RELIQUARY: String = "res://resources/assets/routeimage/Locked_Reliquary.png"
const _IMG_BLOOD_OAK_BARGAIN: String = "res://resources/assets/routeimage/blood_oak_bargain.png"
const _IMG_TRAPPER_CAMP: String = "res://resources/assets/routeimage/trapper_camp.png"
const _IMG_FORKED_STREAM: String = "res://resources/assets/routeimage/forked_stream.png"
const _IMG_RELIC_SMUGGLER: String = "res://resources/assets/routeimage/relic_smuggler.png"
const _IMG_ECHOING_SHRINE: String = "res://resources/assets/routeimage/echoing_shrine.png"
const _IMG_CARAVAN_AMBUSH: String = "res://resources/assets/routeimage/caravan_ambush.png"
const _IMG_MERCENARY_OATH: String = "res://resources/assets/routeimage/mercenary_oath.png"
const _IMG_DEBT_COLLECTORS: String = "res://resources/assets/routeimage/debt_collectors.png"
const _IMG_LAST_CAMPFIRE: String = "res://resources/assets/routeimage/last_campfire.png"
const _IMG_DRAGON: String = "res://resources/assets/routeimage/dragon.png"
const _IMG_THE_EXILE_TWO: String = "res://resources/assets/routeimage/the_exiled_two.png"
const _IMG_THE_RUSTED_SHRINE: String = "res://resources/assets/routeimage/the_rusted_shrine.png"
const _IMG_THE_DESERTER: String = "res://resources/assets/routeimage/the_deserter.png"
const _IMG_THE_HOLLOW_TREE: String = "res://resources/assets/routeimage/the_hollow_tree.png"
const _IMG_THE_WOLF_PACK: String = "res://resources/assets/routeimage/the_wolf_pack.png"
const _IMG_THE_CRYING_KNIGHT: String = "res://resources/assets/routeimage/the_crying_knight.png"
const _IMG_THE_FOG_ALTAR: String = "res://resources/assets/routeimage/the_fog_altar.png"
const _IMG_THE_OLD_MAP: String = "res://resources/assets/routeimage/the_old_map.png"
const _IMG_THE_GAMBLER_CAMP: String = "res://resources/assets/routeimage/the_gambler_camp.png"
const _IMG_THE_FORSAKEN_MESSAGE: String = "res://resources/assets/routeimage/the_forsaken_message.png"
const _IMG_THE_EXILE_RETURNS: String = "res://resources/assets/routeimage/the_exile_returns.png"
const _IMG_THE_TRAITOR_MERCHANT: String = "res://resources/assets/routeimage/the_traitor_merchant.png"
const _IMG_THE_BONE_ROAD: String = "res://resources/assets/routeimage/the_bone_road.png"
const _IMG_THE_SLEEPING_GIANT: String = "res://resources/assets/routeimage/the_sleeping_giant.png"
const _IMG_THE_ACCORD_MESSENGER: String = "res://resources/assets/routeimage/the_accord_messenger.png"
const _IMG_THE_MIRROR_POOL: String = "res://resources/assets/routeimage/the_mirror_pool.png"
const _IMG_THE_KNIGHT_AGAIN: String = "res://resources/assets/routeimage/the_knight_again.png"
const _IMG_THE_ARCHITECT_PROPHECY: String = "res://resources/assets/routeimage/the_architect_prophecy.png"
const _IMG_THE_NAME_EATER_PRELUDE: String = "res://resources/assets/routeimage/the_name-eater_prelude.png"
const _IMG_THE_LAST_EXILE: String = "res://resources/assets/routeimage/the_last_exile.png"
const _IMG_THE_ACCORD_RECKONING: String = "res://resources/assets/routeimage/the_accord_reckoning.png"

static var _events: Dictionary = {}
static var _inited: bool = false
static var _FOREST_POOL: Array[Dictionary] = []


static func _ensure() -> void:
	if not _inited:
		_build_all()


static func get_forest_pool() -> Array[Dictionary]:
	_ensure()
	return _FOREST_POOL.duplicate(true)


static func get_fallback_route_cards(n: int) -> Array[Dictionary]:
	var a: Array[Dictionary] = []
	for i in n:
		a.append(
			{
				"event_id": "forest_patrol" if (i == 0) else "forest_trail",
				"base_weight": 100.0,
				"title": "Patrol" if (i == 0) else "Distant howl",
				"blurb": "Trouble on the path.",
				"preview": _IMG_COMBAT1,
				"min_encounter": 0,
				"act": 1,
				"category": "combat_only",
				"is_boss": false,
				"once_per_run": false,
				"requires_flag": "",
				"arc_id": "",
			}
		)
	return a


static func get_event_data(event_id: String) -> Dictionary:
	_ensure()
	if event_id.begins_with("forest_trail_"):
		return _events.get("forest_trail", _events["forest_patrol"])
	return _events.get(event_id, _events["forest_patrol"])


static func get_route_meta(event_id: String) -> Dictionary:
	_ensure()
	for row in _FOREST_POOL:
		if String((row as Dictionary).get("event_id", "")) == event_id:
			return row
	return {}


static func get_all_event_ids() -> Array[String]:
	_ensure()
	var out: Array[String] = []
	for row in _FOREST_POOL:
		var eid: String = String((row as Dictionary).get("event_id", ""))
		if not eid.is_empty():
			out.append(eid)
	return out


static func get_act_boss_event_id(act: int) -> String:
	match act:
		1:
			return "evt_boss_king_forest"
		2:
			return "evt_boss_haunted"
		3:
			return "evt_boss_dragon"
		_:
			return "evt_boss_dragon"


static func get_event_checks(event_id: String) -> Array[Dictionary]:
	_ensure()
	var data: Dictionary = get_event_data(event_id)
	var out: Array[Dictionary] = []
	var steps: Dictionary = data.get("steps", {})
	for st in steps.values():
		var choices: Array = (st as Dictionary).get("choices", [])
		for ch in choices:
			var d: Dictionary = ch as Dictionary
			if not d.has("check"):
				continue
			out.append(
				{
					"check": String(d.get("check", "")),
					"threshold": int(d.get("threshold", 0)),
				}
			)
	return out


## Shop rows { "item_id", "price" }
static func shop_listing_for_preset(preset: String) -> Array[Dictionary]:
	match preset:
		"taco_stand":
			return [
				{"item_id": "forest_taco", "price": 18},
				{"item_id": "mystery_meat_taco", "price": 30},
				{"item_id": "campfire_burrito", "price": 42},
			]
		"trapper_camp":
			return [
				{"item_id": "minor_healing_potion", "price": 42},
				{"item_id": "forest_taco", "price": 16},
				{"item_id": "bandit_cloth", "price": 18},
				{"item_id": "rat_hide", "price": 12},
			]
		"potions":
			return [
				{"item_id": "minor_healing_potion", "price": 45},
				{"item_id": "healing_potion", "price": 85},
			]
		"weapons":
			return [
				{"item_id": "simple_sword", "price": 80},
				{"item_id": "bandit_dagger", "price": 60},
			]
		"armor":
			return [
				{"item_id": "leather_helmet", "price": 50},
				{"item_id": "iron_helmet", "price": 90},
			]
		"charms":
			return [
				{"item_id": "slime_earring", "price": 40},
				{"item_id": "gemstone_tuning_fork", "price": 120},
			]
		"black_market":
			return [
				{"item_id": "iron_chestplate", "price": 200},
				{"item_id": "minor_healing_potion", "price": 70},
			]
		"guild":
			return [
				{"item_id": "worn_boots", "price": 35},
				{"item_id": "iron_leggings", "price": 110},
				{"item_id": "minor_healing_potion", "price": 40},
			]
		_:
			return [
				{"item_id": "minor_healing_potion", "price": 52},
				{"item_id": "rat_hide", "price": 12},
				{"item_id": "slime_gel", "price": 8},
			]


static func _st(img: String, title: String, body: String, choices: Array) -> Dictionary:
	return {"title": title, "body": body, "image": img, "choices": choices}


static func _cc(label: String, fk: String) -> Dictionary:
	return {"label": label, "outcome": "combat", "fight_key": fk}


static func _ch(label: String, nxt: String) -> Dictionary:
	return {"label": label, "next": nxt}


static func _build_all() -> void:
	if _inited:
		return
	_inited = true
	_build_events()
	_build_pool()


static func _w(
	event_id: String,
	base_weight: float,
	title: String,
	blurb: String,
	preview: String,
	min_enc: int,
	meta: Dictionary = {}
) -> Dictionary:
	var row := {
		"event_id": event_id,
		"base_weight": base_weight,
		"title": title,
		"blurb": blurb,
		"preview": preview,
		"min_encounter": min_enc,
		"act": int(meta.get("act", 1)),
		"category": String(meta.get("category", "story")),
		"is_boss": bool(meta.get("is_boss", false)),
		"once_per_run": bool(meta.get("once_per_run", false)),
		"requires_flag": String(meta.get("requires_flag", "")),
		"arc_id": String(meta.get("arc_id", "")),
	}
	return row


static func _build_pool() -> void:
	_FOREST_POOL = [
		_w("evt_taco_stand", 12, "Taco Stand", "A totally not suspicious looking taco stand in the middle of the forest...", _IMG_SHOP, 0, {"act": 1, "category": "shop"}),
		_w("evt_potion_store", 12, "Potion Store", "A Potion store in the middle of the forest", _IMG_POTION_STORE, 0, {"act": 1, "category": "shop"}),
		_w("evt_chest", 10, "Chest", "A suspicious-looking chest in the middle of the forest...", _IMG_CHEST_FOREST, 0, {"act": 1, "category": "scavenge"}),
		_w("evt_cursed_ring", 8, "Corpse in the Ditch", "A corpse with a ring that should have stayed buried.", _IMG_CURSED_RING, 0, {"act": 1, "category": "risk", "arc_id": "forest_debt"}),
		_w("evt_reliquary", 7, "Locked Reliquary", "Chains, wax, and a bad idea waiting for hands.", _IMG_LOCKED_RELIQUARY, 0, {"act": 1, "category": "risk", "arc_id": "relic_arc"}),
		_w("evt_sword_stone", 8, "Sword in Stone", "A shiny looking sword is embedded in a stone.", _IMG_SWORD_STONE, 0, {"act": 1, "category": "story"}),
		_w("evt_blood_oak_bargain", 7, "Blood Oak Bargain", "A red-leaf oak asks payment before it offers power.", _IMG_BLOOD_OAK_BARGAIN, 0, {"act": 1, "category": "risk"}),
		_w("evt_trapper_camp", 8, "Trapper Camp", "A rough camp offers supplies and questionable opportunities.", _IMG_TRAPPER_CAMP, 0, {"act": 1, "category": "shop"}),
		_w("evt_forked_stream", 8, "Forked Stream", "Two crossings promise very different fights.", _IMG_FORKED_STREAM, 0, {"act": 1, "category": "combat_only"}),
		_w("evt_the_exile_two", 10, "Another Forsaken", "A younger exile waits by the road with empty hands and a hard question.", _IMG_THE_EXILE_TWO, 0, {"act": 1, "category": "story", "arc_id": "forsaking"}),
		_w("evt_the_rusted_shrine", 9, "Rusted Shrine", "An old iron god holds out an empty palm.", _IMG_THE_RUSTED_SHRINE, 0, {"act": 1, "category": "risk", "arc_id": "forsaking"}),
		_w("evt_the_deserter", 8, "The Deserter", "A former Accord soldier offers patrol routes for coin.", _IMG_THE_DESERTER, 0, {"act": 1, "category": "risk"}),
		_w("evt_the_hollow_tree", 8, "The Hollow Tree", "The trunk smells of coins, resin, and poison.", _IMG_THE_HOLLOW_TREE, 0, {"act": 1, "category": "scavenge"}),
		_w("evt_the_wolf_pack", 8, "Wolf Pack", "Wolves fan out in a loose ring, waiting for you to decide first.", _IMG_THE_WOLF_PACK, 0, {"act": 1, "category": "risk"}),
		_w("evt_the_crying_knight", 7, "The Crying Knight", "A giant knight sits in armor and sobs into his gauntlets.", _IMG_THE_CRYING_KNIGHT, 0, {"act": 1, "category": "story"}),
		_w("evt_the_fog_altar", 7, "Fog Altar", "Three candles and a nameless book wait inside a ring of wrong fog.", _IMG_THE_FOG_ALTAR, 0, {"act": 1, "category": "story"}),
		_w("evt_the_old_map", 8, "Old Patrol Map", "A dead scout still grips a half-soaked map tube.", _IMG_THE_OLD_MAP, 0, {"act": 1, "category": "story"}),
		_w("evt_the_gambler_camp", 8, "Gambler Camp", "Dice clatter around a fire and someone waves you over.", _IMG_THE_GAMBLER_CAMP, 0, {"act": 1, "category": "risk"}),
		_w("evt_the_forsaken_message", 6, "Stone Message", "A carved note in old chisel marks asks you to walk east at dawn.", _IMG_THE_FORSAKEN_MESSAGE, 0, {"act": 1, "category": "story", "arc_id": "forsaking"}),
		_w("evt_the_road_remembers", 5, "Roadside Echo", "Someone left words on the stone that feel uncomfortably familiar.", _IMG_CAMP, 0, {"act": 1, "category": "story", "once_per_run": true, "arc_id": "forsaking"}),
		_w("evt_witch_debt", 8, "Debt Comes Due", "The witch remembers the ring.", _IMG_WITCH_DEBT, 0, {"act": 2, "category": "story", "requires_flag": "has_cursed_ring", "arc_id": "forest_debt"}),
		_w("evt_ring_resolution", 6, "Ring Resolution", "Settle the ring's debt before it settles yours.", _IMG_RING_RESOLUTION, 0, {"act": 2, "category": "story", "requires_flag": "has_cursed_ring", "once_per_run": true, "arc_id": "forest_debt"}),
		_w("evt_relic_smuggler", 6, "Relic Smuggler", "A smuggler carries forbidden relic stock through the trees.", _IMG_RELIC_SMUGGLER, 0, {"act": 2, "category": "risk", "arc_id": "relic_arc"}),
		_w("evt_echoing_shrine", 7, "Echoing Shrine", "A shrine hums in tones that test your body.", _IMG_ECHOING_SHRINE, 0, {"act": 2, "category": "story"}),
		_w("evt_caravan_ambush", 6, "Caravan Ambush", "Wagons burn while raiders close in.", _IMG_CARAVAN_AMBUSH, 0, {"act": 2, "category": "combat_only"}),
		_w("evt_the_exile_returns", 7, "Exile Returns", "Someone you fed in the Wilds found you again.", _IMG_THE_EXILE_RETURNS, 0, {"act": 2, "category": "story", "requires_flag": "exile_ally", "once_per_run": true, "arc_id": "forsaking"}),
		_w("evt_the_traitor_merchant", 7, "Traitor Merchant", "A merchant smiles too easily while their prices stay suspiciously low.", _IMG_THE_TRAITOR_MERCHANT, 0, {"act": 2, "category": "risk"}),
		_w("evt_the_bone_road", 7, "Bone Road", "Skulls pave a road someone wanted you to remember.", _IMG_THE_BONE_ROAD, 0, {"act": 2, "category": "risk"}),
		_w("evt_the_sleeping_giant", 6, "Sleeping Giant", "A moss-armored giant sleeps in the middle of your route.", _IMG_THE_SLEEPING_GIANT, 0, {"act": 2, "category": "story"}),
		_w("evt_the_accord_messenger", 7, "Accord Messenger", "A frightened courier in Accord colors stumbles into your path.", _IMG_THE_ACCORD_MESSENGER, 0, {"act": 2, "category": "risk", "arc_id": "forsaking"}),
		_w("evt_the_architect_prophecy", 6, "Architect Prophecy", "A dead Forsaken carries a letter signed by the Architect.", _IMG_THE_ARCHITECT_PROPHECY, 0, {"act": 2, "category": "story", "arc_id": "forsaking"}),
		_w("evt_the_mirror_pool", 6, "Mirror Pool", "Your reflection waits a moment too long before moving.", _IMG_THE_MIRROR_POOL, 0, {"act": 2, "category": "story", "arc_id": "forsaking"}),
		_w("evt_the_knight_again", 5, "The Knight Again", "The weeping knight reappears, somehow even louder than before.", _IMG_THE_KNIGHT_AGAIN, 0, {"act": 2, "category": "story", "requires_flag": "befriended_weeping_knight", "once_per_run": true, "arc_id": "forsaking"}),
		_w("evt_man_suit", 6, "Man in a Suit", "A strange man in a suit. He seems to offer something.", _IMG_MAN_SUIT, 0, {"act": 3, "category": "story"}),
		_w("evt_king_forest", 7, "King Of The Forest", "A self-proclaimed \"king of the forest\" stands in the distance.", _IMG_KING_FOREST, 0, {"act": 3, "category": "subclass", "once_per_run": true}),
		_w("evt_strange_man", 7, "Strange Man", "A man blocks the road with a calm threat.", _IMG_COMBAT1, 0, {"act": 3, "category": "combat_only"}),
		_w("evt_mercenary_oath", 6, "Mercenary Oath", "Three banners offer three different creeds.", _IMG_MERCENARY_OATH, 0, {"act": 3, "category": "story", "once_per_run": true}),
		_w("evt_debt_collectors", 7, "Debt Collectors", "Ledger-keepers demand what the road says you owe.", _IMG_DEBT_COLLECTORS, 0, {"act": 3, "category": "risk", "requires_flag": "has_cursed_ring", "arc_id": "forest_debt"}),
		_w("evt_last_campfire", 7, "Last Campfire", "A final rest asks whether you want safety or momentum.", _IMG_LAST_CAMPFIRE, 0, {"act": 3, "category": "story", "once_per_run": true}),
		_w("evt_the_name_eater_prelude", 7, "Name-Eater Prelude", "You finally see the engine that erases people from memory.", _IMG_THE_NAME_EATER_PRELUDE, 0, {"act": 3, "category": "story", "once_per_run": true, "arc_id": "forsaking"}),
		_w("evt_the_last_exile", 6, "The Last Exile", "Someone you once helped waits by the final gate.", _IMG_THE_LAST_EXILE, 0, {"act": 3, "category": "story", "requires_flag": "exile_knows_your_goal", "once_per_run": true, "arc_id": "forsaking"}),
		_w("evt_your_message_found", 6, "Your Message Found", "Someone answered the words you carved back in the Wilds.", _IMG_CAMP, 0, {"act": 3, "category": "story", "requires_flag": "left_message", "once_per_run": true, "arc_id": "forsaking"}),
		_w("evt_the_accord_reckoning", 8, "Accord Reckoning", "At the final door, your choices come due.", _IMG_THE_ACCORD_RECKONING, 0, {"act": 3, "category": "story", "once_per_run": true, "arc_id": "forsaking"}),
		_w("evt_boss_king_forest", 100, "Boss: Group of Evil Bandits", "A ruthless bandit crew locks down the forest road.", _IMG_FOREST_BANDITS, 0, {"act": 1, "category": "boss", "is_boss": true, "once_per_run": true}),
		_w("evt_boss_haunted", 100, "Boss: Haunted Clearing", "The clearing itself rises to strike you down.", _IMG_HAUNTED_BOSS, 0, {"act": 2, "category": "boss", "is_boss": true, "once_per_run": true}),
		_w("evt_boss_strange_man", 100, "Boss: The Strange Man", "The final debt collector waits at the treeline.", _IMG_STRANGE_MAN, 0, {"act": 3, "category": "boss", "is_boss": true, "once_per_run": true}),
		_w("evt_boss_dragon", 100, "Boss: The Ashen Dragon", "A colossal dragon coils around the final gate and burns the road itself.", _IMG_DRAGON, 0, {"act": 3, "category": "boss", "is_boss": true, "once_per_run": true}),
	]


static func _build_events() -> void:
	_events["forest_patrol"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_COMBAT1,
				"Patrol",
				"Armed figures step from the brush like they rehearsed it. Trouble already waited, already bored — and it has questions about your direction.",
				[_cc("Fight", "forest_default")],
			),
		},
	}
	_events["forest_trail"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CURSED_RING,
				"The trail",
				"A howl threads the trees; it might be wind, might be teeth. You follow the sound until you feel like part of the same warning.",
				[_cc("Engage", "wolf")],
			),
		},
	}
	# Shops
	_events["evt_taco_stand"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_SHOP,
				"Taco Stand",
				"A totally not suspicious looking taco stand in the middle of the forest has somehow found the flattest patch of dirt between two ancient trees. A hand-painted menu swings from a nail. The smell is warm, spicy, and almost convincing enough to ignore the fact that there is no road wide enough for this stand to have arrived here honestly.",
				[
					{
						"label": "Order food (open taco shop)",
						"outcome": "shop",
						"shop_preset": "taco_stand",
						"shop_title": "Taco Stand",
						"shop_bg": _IMG_SHOP,
						"post_shop_fight": "",
					},
					_cc("This is too suspicious. Move on.", ""),
				],
			),
		},
	}
	_events["evt_potion_store"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_POTION_STORE,
				"Potion Store",
				"A Potion store in the middle of the forest. It has a door, a sign, a bell, and absolutely no surrounding town to explain any of those things. Bottles glow behind dusty windows, and the smell of herbs leaks out through the frame like steam from a kettle.",
				[
					{
						"label": "Enter the potion store",
						"outcome": "shop",
						"shop_preset": "potions",
						"shop_title": "Potion Store",
						"shop_bg": _IMG_INSIDE_POTION_STORE,
						"post_shop_fight": "",
					},
					_cc("Leave the impossible storefront alone.", ""),
				],
			),
		},
	}
	_events["evt_king_forest"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_KING_FOREST,
				"King Of The Forest",
				"The king approaches you, and says \"You seem competent! I shall promote you from a knight to a commander!\"",
				[
					{
						"label": "Accept (Subclass: Knight -> Commander)",
						"outcome": "subclass_commander",
					},
					_cc("Get weirded out and run away", ""),
				],
			),
		},
	}
	_events["evt_potion_seller"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_WITCH_DEBT,
				"Potion seller",
				"The path narrows where a handcart has been wrestled between two fat oaks. Glass vials clink in neat rows — reds that look like wine, blues that look like bruises, greens that promise sleep or waking depending on the label you cannot quite read. The seller is a woman with ink-stained fingers and a voice that has talked a hundred travelers out of bleeding to death. She does not look up at first; she is counting coins as if they were heartbeats. \"Stock up while your skin is still yours,\" she murmurs, as if quoting a prayer she wrote herself. The forest listens when money changes hands here; something small and greedy always answers the clink.",
				[
					{
						"label": "Step up to the cart (open shop — trouble may follow)",
						"outcome": "shop",
						"shop_preset": "potions",
						"post_shop_fight": "goblin",
					},
					_cc("Politely refuse and keep walking", "forest_default"),
				],
			),
		},
	}
	_events["evt_armorer"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_WITCH_DEBT,
				"Traveling armorer",
				"A wagon heavy with leather straps and iron rings has sunk a wheel-rut into the mud so deep it might be permanent. Hammers ring in slow rhythm; sparks crawl along the awning like fireflies that forgot how to fly. The armorer wipes soot from his brow with a rag that used to be a banner. He sizes you the way a butcher sizes a joint — not cruel, just practiced. \"Steel does not care who holds it,\" he says, tapping a blade that hums against your teeth. \"But I do. Step inside if you want honest weight. Step away if you cannot pay — the road behind you is already watching.\"",
				[
					{
						"label": "Enter the cart (shop — expect company after)",
						"outcome": "shop",
						"shop_preset": "weapons",
						"post_shop_fight": "bandit",
					},
					_cc("Decline — keep your coin and your distance", "thug"),
				],
			),
		},
	}
	_events["evt_charm_peddler"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_RING_RESOLUTION,
				"Charm peddler",
				"A crooked stand hangs with hooks that have never been straight: bone, glass, wire twisted into knots that hurt to follow with your eyes. The peddler grins with too many teeth — or maybe the light is wrong. \"Every charm is a story someone else survived,\" he whispers, as if sharing a dirty secret. \"You do not wear them. They wear you — just a little, just enough to matter when the dice fall wrong.\" The air smells of ozone and old perfume. Somewhere in the trees, a branch snaps, too synchronized to be wind.",
				[
					{
						"label": "Browse the hooks (shop — then eight legs or worse)",
						"outcome": "shop",
						"shop_preset": "charms",
						"post_shop_fight": "spider",
					},
					_cc("Walk on — superstition is its own tax", "forest_default"),
				],
			),
		},
	}
	_events["evt_black_market"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_LOCKED_RELIQUARY,
				"Black market fence",
				"Lantern light does not belong here — yet a hooded figure has arranged one anyway, as if daring the forest to complain. Crates sit on oilcloth; the shapes inside do not match any honest quartermaster's list. Coins click in a velvet bag like insects in a jar. \"No writs,\" the fence breathes. \"No names. Plenty of witnesses — but none who will remember you kindly.\" The path behind you feels longer than it was. The path ahead smells like rain on hot iron. Whatever you buy, you will carry it in more than your pack.",
				[
					{
						"label": "Do business in shadow (shop — authority may disagree)",
						"outcome": "shop",
						"shop_preset": "black_market",
						"post_shop_fight": "guards",
					},
					_cc("Slip away before the sale turns into a sentence", "forest_medium"),
				],
			),
		},
	}
	_events["evt_guild_quartermaster"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Guild quartermaster",
				"Crates stamped with a seal you half-recognize are stacked like fortifications. The quartermaster's quill scratches parchment with the sound of a blade being sharpened slowly. \"If you are guild-touched, you eat,\" he says without looking up. \"If you are not, you still eat — you just sign first.\" Ink smears on his thumb like old blood. Through the flap, you see folded cloaks, bundled rations, and a rack of weapons cleaned to a mirror shine — each reflection a narrow version of yourself, asking what you are willing to owe for certainty.",
				[
					{
						"label": "Sign for supplies (open guild shop)",
						"outcome": "shop",
						"shop_preset": "guild",
						"post_shop_fight": "",
					},
					_cc("Pass — keep your name off his paper", "forest_soft"),
				],
			),
		},
	}
	# STR/CON
	_events["evt_sword_stone"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_SWORD_STONE,
				"Sword in Stone",
				"You see a shiny looking sword embedded in a stone.",
				[_ch("Approach", "approach"), _cc("Leave", "")],
			),
			"approach": _st(
				_IMG_SWORD_STONE,
				"Sword in Stone",
				"You approach the sword.",
				[
					{
						"label": "Try to pull it out (STR 4+)",
						"outcome": "sword_pull",
					},
					_cc("Leave", ""),
				],
			),
			"p_win": _st(
				_IMG_SWORD_RETRIEVED,
				"Sword Retrieved",
				"You successfully retrieved a shiny looking sword.",
				[_cc("Leave", "")],
			),
			"p_lose": _st(
				_IMG_SWORD_STONE,
				"Sword in Stone",
				"You tried to pull the sword out, and hurt yourself.",
				[_cc("Leave", "")],
			),
		},
	}
	_events["evt_reliquary"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Locked reliquary",
				"A box the size of a child's coffin sits half-buried in leaf-litter, wrapped in chains that have rusted into art. Wax seals flake when you breathe near them; beneath, runes crawl like slow insects under glass. Your tongue tastes of pennies and storm air — the body warning you before the mind agrees. Whatever sleeps inside is not asleep the way animals sleep. It is asleep the way a held breath is asleep: waiting for you to make a mistake loud enough to justify waking.",
				[
					_ch("Pry the seal (STR 4+)", "str"),
					_ch("Endure the ward (CON 3+)", "con"),
					_ch("Back off", "leave2"),
				],
			),
			"str": _st(
				_IMG_LOCKED_RELIQUARY, "Strain", "Metal groans; your knuckles answer.",
				[
					{
						"label": "Break it",
						"check": "STR",
						"threshold": 4,
						"pass_next": "loot1",
						"fail_next": "hurt",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
					}
				],
			),
			"con": _st(
				_IMG_LOCKED_RELIQUARY, "Endure", "Light cuts, but you can outlast a wound that wants drama.",
				[
					{
						"label": "Stand",
						"check": "CON",
						"threshold": 3,
						"pass_next": "loot1",
						"fail_next": "hurt",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
					}
				],
			),
			"loot1": _st(
				_IMG_LOCKED_RELIQUARY, "Dusty prize", "Gel, leather, a story for camp.",
				[
					{
						"label": "Take it",
						"outcome": "loot",
						"loot": [{"item_id": "slime_gel", "qty": 2}, {"item_id": "goblin_leather", "qty": 1}],
						"then_combat": "forest_soft",
					}
				],
			),
			"hurt": _st(
				_IMG_COMBAT1, "Backlash", "The reliquary answers offense with teeth.",
				[_cc("Fight the echo", "haunted_undead")],
			),
			"leave2": _st(
				_IMG_LOCKED_RELIQUARY, "Nope", "You leave cursed bargains for braver fools.",
				[_cc("Onward", "bandit")],
			),
		},
	}
	_events["evt_warded"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Warded", "A line in the world your skin does not like.",
				[
					{
						"label": "Step through (CON 3+)",
						"check": "CON",
						"threshold": 3,
						"pass_next": "ok",
						"fail_next": "bad",
					},
					_ch("Go around", "around"),
				],
			),
			"ok": _st(
				_IMG_CAMP, "Free breath", "Pressure lifts past the mark. Not kindness — physics.",
				[_cc("Still watched", "wraith")],
			),
			"bad": _st(
				_IMG_COMBAT1, "Tear", "Ward spits. Something licks the spill.",
				[_cc("Hold fast", "haunted_undead")],
			),
			"around": _st(
				_IMG_CAMP, "Detour", "Longer path. The forest still charges interest.",
				[_cc("Pay in time", "forest_medium")],
			),
		},
	}
	_events["evt_ledge"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_COMBAT1, "Ledge", "Reach. Breathe. Do not be clever about gravity.",
				[
					{
						"label": "Brace (CON 2+)",
						"check": "CON",
						"threshold": 2,
						"pass_next": "loot2",
						"fail_next": "fall",
					},
					{
						"label": "Leap (STR 4+)",
						"check": "STR",
						"threshold": 4,
						"pass_next": "loot2",
						"fail_next": "fall",
					},
					_ch("Nope", "back"),
				],
			),
			"loot2": _st(
				_IMG_CAMP, "Prize", "A bundle, threadbare but yours.",
				[
					{
						"label": "Stash it",
						"outcome": "loot",
						"loot": [{"item_id": "bandit_cloth", "qty": 1}],
						"then_combat": "forest_default",
					}
				],
			),
			"fall": _st(
				_IMG_COMBAT1, "Scrape", "Stone wins a layer of you. Something waits below.",
				[_cc("Stand up in trouble", "wolf")],
			),
			"back": _st(
				_IMG_CAMP, "Refuse the drop", "Long way. Safer? Unclear. Alive? So far.",
				[_cc("Still have to get through", "forest_default")],
			),
		},
	}
	_events["evt_runestone"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Runestones", "A hum. A dare. A circle that is not a hug.",
				[
					{
						"label": "Shatter a stone (STR 2+)",
						"check": "STR",
						"threshold": 2,
						"pass_next": "calm",
						"fail_next": "angry",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
					}
				],
			),
			"calm": _st(
				_IMG_CAMP, "Silence", "The ring exhales. A shard in your hand clicks once.",
				[_cc("Noise still travels", "forest_default")],
			),
			"angry": _st(
				_IMG_COMBAT1, "Shout", "The circle shouts back. A guest was waiting.",
				[_cc("Answer", "witch")],
			),
		},
	}
	_events["evt_boulder"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Boulder", "A mass that would rather be a wall.",
				[
					{
						"label": "Heave (STR 3+)",
						"check": "STR",
						"threshold": 3,
						"pass_next": "cleared",
						"fail_next": "stuck",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
					},
					_ch("Detour", "long"),
				],
			),
			"cleared": _st(
				_IMG_CAMP, "Cleared", "Dust, sweat, a gap big enough to live through.",
				[_cc("Walk through", "forest_soft")],
			),
			"stuck": _st(
				_IMG_CAMP, "Wasted", "The stone yawns. Night comes fast when you are tired.",
				[_cc("What hunts tired things", "beast_pair")],
			),
			"long": _st(
				_IMG_CAMP, "Longer grade", "You keep skin; you pay time. Fair trade, maybe.",
				[_cc("Move", "forest_default")],
			),
		},
	}
	# Risks
	_events["evt_man_suit"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_MAN_SUIT,
				"Man in a Suit",
				"You look at a strange man. He stands in the middle of the forest wearing a suit too clean for mud, rain, or common sense. He says nothing at first. He only watches, patient and perfectly still, as if he expected you at this exact point in the trees.",
				[
					_cc("Get weirded out and leave", ""),
					_ch("Approach the man", "pills"),
				],
			),
			"pills": _st(
				_IMG_MAN_PILL,
				"The pills",
				"You approach the man, and he offers 2 pills: The red pill, and the blue pill.",
				[
					{
						"label": "Red Pill",
						"outcome": "run_end",
						"end_message": "You escaped the matrix... or did you...?\n\n(You took the poisoned pill, and died on the spot)",
					},
					{"label": "Blue Pill", "outcome": "matrix_blue", "next_step": "blue"},
					_cc("Move on", ""),
				],
			),
			"blue": _st(
				_IMG_MAN_PILL,
				"The blue pill",
				"You swallow the blue pill. Cold spreads behind your eyes, then warmth rolls through your ribs like sunlight through glass. You feel particularly refreshed.",
				[_cc("Move on", "")],
			),
		},
	}
	_events["evt_cursed_ring"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Corpse in the ditch",
				"The ditch is shallow — more insult than grave. Mud has dried in cracked lines across a stranger's sleeve, and yet the hand that juts from the earth looks almost posed, palm up, fingers half-curled as if offering a secret. A ring catches light it has no right to hold: greenish metal, a stone too dark to reflect sky. Warmth breathes up from it when you merely think about touching it, the way fever breathes under a closed door. Flies drone, lazy and drunk. Somewhere, a crow laughs once and refuses to explain itself.",
				[
					{
						"label": "Slip the ring free (take it — debts follow)",
						"outcome": "loot",
						"loot": [{"item_id": "slime_earring", "qty": 1}],
						"grants_flag": "has_cursed_ring",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
						"arena_modifier": "wards_active",
						"then_combat": "witch",
					},
					_ch("Bury the hand with the ring — wonder forever", "leaveb"),
				],
			),
			"leaveb": _st(
				_IMG_CAMP, "Dirt on hands", "You will wonder. That is enough curse.",
				[_cc("Go", "forest_default")],
			),
		},
	}
	_events["evt_spring"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Glowing spring",
				"Water should not glow the way this water glows — not unless something beneath the stones is dreaming with its mouth open. The spring pools in a basin of smooth black rock, ringed by petals that have no business blooming this deep under canopy. Steam rises without heat; cold climbs your shins anyway. Your reflection wavers and comes back wrong for half a heartbeat, as if the surface remembered someone else first. Thirst is a small animal in your throat, scratching. The forest has not offered you many gifts without teeth; this one hums like a lullaby and smells like copper.",
				[
					{
						"label": "Drink deep (full heal — something may notice)",
						"outcome": "full_heal",
						"then_combat": "orc",
					},
					{
						"label": "Sip only a little (small heal, lighter footprint)",
						"outcome": "heal_carry",
						"amount": 6,
						"then_combat": "forest_soft",
					},
					_ch("Pass", "pass"),
				],
			),
			"pass": _st(
				_IMG_CAMP, "Thirsty anyway", "The glow does not need you. You still feel watched.",
				[_cc("Move", "forest_default")],
			),
		},
	}
	_events["evt_chest"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CHEST_FOREST,
				"Chest",
				"You approach a suspicious-looking chest in the middle of the forest. This could be a trap.",
				[
					_cc("Run away", ""),
					{
						"label": "Open the chest",
						"outcome": "chest_loot",
						"next_step": "open",
					},
				],
			),
			"open": _st(
				_IMG_CHEST_OPEN,
				"Chest Opened",
				"You found a lot of loot in the chest!",
				[_cc("Leave", "")],
			),
		},
	}
	_events["evt_idol"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "The idol", "A mouth for promises you have not written yet.",
				[
					{
						"label": "Touch the crown (XP, then a fight comes)",
						"outcome": "add_xp",
						"xp": 20,
						"then_combat": "mage",
					},
					_ch("Nope", "not2"),
				],
			),
			"not2": _st(
				_IMG_CAMP, "Rejection", "The whisper sours, then hushes. A win with interest.",
				[_cc("Go", "forest_default")],
			),
		},
	}
	# Combat
	_events["evt_strange_man"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_HAUNTED_BOSS,
				"Strange man",
				"He stands where the path should be empty, hands loose, boots planted as if he grew there overnight. No pack, no banner, no reason — just eyes that track you the way a hawk tracks a mouse that still believes it is hidden. When he speaks, his voice is ordinary. That is what makes your skin crawl. \"Wrong road,\" he says softly, as if apologizing for the world. \"Or right road, wrong hour.\" His weight shifts forward a hair; not a threat yet — a promise that the next second can become one without asking permission. The birds have stopped. The insects too. Even the wind is holding its breath to listen.",
				[_cc("Answer steel with steel", "strange_man")],
			),
		},
	}
	_events["evt_toll"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_STRANGE_MAN,
				"Bandit toll",
				"Rope stretches between two trees at chest height, weighted with bells that do not ring until they mean to. Three figures materialize from nowhere the way smoke gathers — not fast, not slow, simply inevitable. The leader hooks a thumb through his belt where coin should hang; his grin is a practiced tool. \"Twenty gold,\" he says, as if naming a weather condition. \"Or we teach you how rope writes poetry on pride.\" Behind him, a bowstring whispers against leather. The road is yours if you can pay for the syllable.",
				[
					{
						"label": "Pay twenty gold for safe passage",
						"outcome": "pay_gold",
						"cost": 20,
						"pass_next": "ok2",
						"fail_next": "broke2",
					},
					_cc("Refuse — let them earn it", "pair_bandits"),
				],
			),
			"ok2": _st(
				_IMG_CAMP, "Pass", "Teeth and blades part. Money, the universal language.",
				[_cc("Go", "forest_soft")],
			),
			"broke2": _st(
				_IMG_COMBAT1, "Empty purse", "You learn what happens when a toll is a suggestion.",
				[_cc("Fight for passage", "pair_bandits")],
			),
		},
	}
	_events["evt_beast_den"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Beast stink", "You know what this is. You go anyway.",
				[_cc("Clear the den", "beast_pair")],
			),
		},
	}
	_events["evt_haunted"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Haunted clearing",
				"The sun is wrong here — too white, too thin, as if filtered through milk. Your breath fogs and vanishes too fast. A bell tolls once in your inner ear without a tower to justify it. Shapes at the treeline stand too still to be deer; when you glance away, they inch closer in the corner of your vision. A name rides the wind, almost yours, almost not. The clearing wants you to admit you are afraid out loud. Fear is the toll; courage is just fear with a sword in its hand.",
				[_cc("Face what lingers", "haunted_undead")],
			),
		},
	}
	_events["evt_rival"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_COMBAT1,
				"Rival adventurer",
				"The trail widens just enough for two — and the other traveler has already claimed the center as if birthright. Leathers oiled to a soft gleam, blade hung for a cross draw, smile that lands like a slap. \"I know that look,\" they say, rolling a shoulder loose. \"You think you are the protagonist here.\" Ash crunches under their boot in a rhythm meant to be heard. Behind their eyes lives a ledger: wins, losses, grudges kept warm. There is not enough road for both stories. Not enough glory to split without it turning into math. Talk time is over; the forest loves a duel because it never has to pick sides — only clean up.",
				[_cc("Accept the duel", "mini_rival")],
			),
		},
	}
	_events["evt_witch"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Familiar chitin", "It blocks your way home. It does not ask.",
				[_cc("Cut it down", "swamp_witch")],
			),
		},
	}
	# benefits
	_events["evt_fey"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Fey Wanderer",
				"Hail! Have you come to explore this wondrous part of the forest too? The stranger steps from a curtain of hanging moss as if the forest itself had parted for him. His voice is honey over steel — warm, musical, and a little too interested in your breath. \"I seek out places like this wherever I go,\" he says, turning a palm toward the bruised-purple light that filters through the canopy. \"Old roads remember old bargains. I can teach you my ways if you wish to learn — how to read the lie in a bird's call, how to walk so the roots do not gossip. Or…\" He tilts his head; his eyes glitter with something that is not quite mischief and not quite mercy. \"You could simply take what the wild offers and be on your way. The wood always charges interest either way.\"",
				[
					{
						"label": "Accept the fey pact (+1 stat point and a small heal)",
						"outcome": "subclass_fey",
						"once_per_run": true,
					},
					{
						"label": "Scavenge the magical verge instead (small blessing only — heal, then move on)",
						"outcome": "heal_carry",
						"amount": 8,
						"then_combat": "forest_soft",
					},
				],
			),
		},
	}
	_events["evt_shrine"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Roadside shrine",
				"A niche carved into stone holds a candle that should have guttered hours ago — yet the flame stands straight, smokeless, patient. Offerings crowd the ledge: coins blackened by weather, ribbons faded to the color of forgetting, a child's toy missing one eye. The air here is thicker, slower, as if time has agreed to be polite. Your shoulders unclench before you decide to trust the place. Kneeling feels less like prayer and more like admitting you are tired in a language your body understands. Whatever watches from the treeline does not rush you. That is either mercy… or confidence.",
				[
					{
						"label": "Kneel and rest (full heal — peace is rarely free)",
						"outcome": "full_heal",
						"then_combat": "forest_default",
					}
				],
			),
		},
	}
	_events["evt_mentor"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Mentor", "He does not make it easy. He makes it true enough to keep.",
				[
					{
						"label": "Accept the training",
						"outcome": "add_points",
						"then_combat": "forest_default",
					}
				],
			),
		},
	}
	_events["evt_windfall"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Lucky", "A shard, a glint, a story that ends in your pack.",
				[
					{
						"label": "Pocket it",
						"outcome": "loot",
						"loot": [{"item_id": "pyrrhite_shard", "qty": 1}],
						"then_combat": "forest_default",
					}
				],
			),
		},
	}
	# Scavenge
	_events["evt_scavenge_1"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Thicket", "Brambles love pride.",
				[
					{
						"label": "Hack a path (STR 2+)",
						"check": "STR",
						"threshold": 2,
						"pass_next": "win1",
						"fail_next": "lose1",
					},
					{
						"label": "Suffer through (CON 2+)",
						"check": "CON",
						"threshold": 2,
						"pass_next": "win1",
						"fail_next": "lose1",
					},
				],
			),
			"win1": _st(
				_IMG_CAMP, "Prize in thorns", "Leather you did not own before.",
				[
					{
						"label": "Take it",
						"outcome": "loot",
						"loot": [{"item_id": "goblin_leather", "qty": 1}],
						"then_combat": "forest_default",
					}
				],
			),
			"lose1": _st(
				_IMG_CAMP, "Bled for nothing", "Well, not nothing — a smell that draws teeth.",
				[_cc("Fight what follows", "spider")],
			),
		},
	}
	_events["evt_scavenge_2"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Riverbank", "Silt, shine, a cold that tries to be honest.",
				[
					{
						"label": "Wade and reach (CON 2+)",
						"check": "CON",
						"threshold": 2,
						"pass_next": "got1",
						"fail_next": "slip1",
					}
				],
			),
			"got1": _st(
				_IMG_CAMP, "Hooked", "Iron worth carrying.",
				[
					{
						"label": "Stash the scrap",
						"outcome": "loot",
						"loot": [{"item_id": "iron_fragment", "qty": 1}],
						"then_combat": "forest_default",
					}
				],
			),
			"slip1": _st(
				_IMG_COMBAT1, "Current and teeth", "Wet, loud, and not alone in it.",
				[_cc("Fight in the muck", "wolf")],
			),
		},
	}
	_events["evt_scavenge_3"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Abandoned camp", "Ashes still taste like someone’s meal.",
				[_ch("Search the bedrolls", "search1"), _ch("Skirt the coals", "edge1")],
			),
			"search1": _st(
				_IMG_CAMP, "Find", "Cloth, guilt, a reason to be loud.",
				[
					{
						"label": "Take it",
						"outcome": "loot",
						"loot": [{"item_id": "bandit_cloth", "qty": 1}],
						"then_combat": "bandit",
					}
				],
			),
			"edge1": _st(
				_IMG_CAMP, "Careful", "You avoid a trap, walk into a stare anyway.",
				[_cc("Meet it", "thug")],
			),
		},
	}
	_events["evt_scavenge_4"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Mushroom ring", "A circle is an argument in biology.",
				[
					{
						"label": "Pick a cap and eat the tale",
						"outcome": "combat",
						"fight_key": "giant_spider",
					},
					_ch("Not hungry for myth", "no4"),
				],
			),
			"no4": _st(
				_IMG_CAMP, "Wisdom", "The ring does not get your story today.",
				[_cc("Go", "forest_default")],
			),
		},
	}
	_events["evt_lost_child"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Voice", "Small and wrong, like a hook dressed as a child.",
				[_ch("Walk into the open", "trap1"), _ch("Call from a distance", "call1")],
			),
			"trap1": _st(
				_IMG_COMBAT1, "Bait", "Rope, blades, a joke old as roads.",
				[_cc("Cut your way out", "pair_bandits")],
			),
			"call1": _st(
				_IMG_CAMP, "Hollow echo", "The forest is a ventriloquist. You still breathe.",
				[_cc("Press on, smarter", "forest_default")],
			),
		},
	}
	_events["evt_broken_cart"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP, "Broken cart", "A wheel split, grain spilled, vultures in every sense.",
				[
					{
						"label": "Heave the axle (STR 3+)",
						"check": "STR",
						"threshold": 3,
						"pass_next": "pay1",
						"fail_next": "tired1",
					}
				],
			),
			"pay1": _st(
				_IMG_CAMP, "Gratitude", "A few coins, a shaky name, a point west.",
				[
					{
						"label": "Accept payment",
						"outcome": "gold_gain",
						"amount": 12,
						"then_combat": "forest_soft",
					}
				],
			),
			"tired1": _st(
				_IMG_CAMP, "Strain", "The cart wins. The forest smells opportunity.",
				[_cc("Pay in blood", "wolf")],
			),
		},
	}
	_events["evt_blood_oak_bargain"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_BLOOD_OAK_BARGAIN,
				"Blood Oak Bargain",
				"A towering red oak bleeds sap from old cuts. Its roots form a shallow bowl, and each drop that lands sounds like a heartbeat.",
				[
					{
						"label": "Offer blood for a blessing (-8 HP)",
						"outcome": "heal_carry",
						"amount": -8,
						"grants_flag": "blood_oak_bargain",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
						"arena_modifier": "muddy_ground",
						"then_combat": "blood_oak_bloom",
					},
					{
						"label": "Cut a root and steal power (+1 point)",
						"outcome": "add_points",
						"grants_flag": "blood_oak_theft",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 2,
						"then_combat": "blood_oak_wrath",
					},
					_cc("Back away slowly", "forest_medium"),
				],
			),
		},
	}
	_events["evt_trapper_camp"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_TRAPPER_CAMP,
				"Trapper Camp",
				"A weather-beaten camp crouches between pine trunks. Dried pelts sway over a low fire while a trapper sharpens hooks and watches your hands.",
				[
					{
						"label": "Trade for field supplies",
						"outcome": "shop",
						"shop_preset": "trapper_camp",
						"shop_title": "Trapper Camp",
						"shop_bg": _IMG_SHOP,
						"post_shop_fight": "trapper_poachers",
					},
					{
						"label": "Rummage through scrap piles",
						"outcome": "chest_loot",
						"arena_modifier": "muddy_ground",
						"next_step": "rummage",
					},
					_cc("Move before trouble starts", "forest_soft"),
				],
			),
			"rummage": _st(
				_IMG_TRAPPER_CAMP,
				"Bad Timing",
				"The scrap includes usable straps and ore, but the noise draws predators from the brush.",
				[_cc("Defend the camp", "trapper_poachers")],
			),
		},
	}
	_events["evt_forked_stream"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_FORKED_STREAM,
				"Forked Stream",
				"The trail splits at a stream: one branch glows with soft pollen-light, the other chokes with thorn-vines and black water.",
				[
					{
						"label": "Take the bright crossing",
						"outcome": "combat",
						"fight_key": "stream_guardians",
						"arena_modifier": "spring_blessing",
					},
					{
						"label": "Push through thornwater",
						"outcome": "combat",
						"fight_key": "stream_thornpack",
						"arena_modifier": "muddy_ground",
					},
					_cc("Camp and cross later", "forest_soft"),
				],
			),
		},
	}
	_events["evt_relic_smuggler"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_RELIC_SMUGGLER,
				"Relic Smuggler",
				"A hooded broker unfolds velvet wraps of cursed metal and asks no questions except whether you can pay now.",
				[
					{
						"label": "Pay 45 gold for relic stock",
						"outcome": "pay_gold",
						"cost": 45,
						"pass_next": "bought",
						"fail_next": "broke",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": -1,
					},
					{
						"label": "Take it by force",
						"outcome": "combat",
						"fight_key": "smuggler_enforcers",
						"arena_modifier": "wards_active",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 2,
					},
					_cc("Walk away", "forest_medium"),
				],
			),
			"bought": _st(
				_IMG_RELIC_SMUGGLER,
				"Quiet Transaction",
				"The smuggler counts your coins twice, tosses you sealed bundles, and disappears before the fog can remember his face.",
				[
					{
						"label": "Take the stash and move",
						"outcome": "loot",
						"loot": [
							{"item_id": "iron_fragment", "qty": 2},
							{"item_id": "bandit_cloth", "qty": 1},
							{"item_id": "minor_healing_potion", "qty": 1},
						],
						"then_combat": "smuggler_pursuit",
					}
				],
			),
			"broke": _st(
				_IMG_RELIC_SMUGGLER,
				"No Credit",
				"He snaps the case shut. \"Then your blood buys the lesson.\"",
				[_cc("Fight for your life", "smuggler_enforcers")],
			),
		},
	}
	_events["evt_echoing_shrine"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_ECHOING_SHRINE,
				"Echoing Shrine",
				"The stones hum at a pitch that rattles your ribs. Runes pulse whenever your breathing matches the shrine's cadence.",
				[
					{
						"label": "Strike the center pillar (STR 4+)",
						"check": "STR",
						"threshold": 4,
						"pass_next": "str_pass",
						"fail_next": "fail",
					},
					{
						"label": "Endure the resonance (CON 4+)",
						"check": "CON",
						"threshold": 4,
						"pass_next": "con_pass",
						"fail_next": "fail",
					},
					_cc("Leave the shrine untouched", "forest_soft"),
				],
			),
			"str_pass": _st(
				_IMG_ECHOING_SHRINE,
				"Shattered Tone",
				"The pillar cracks; harmonic force floods your limbs before the shrine falls silent.",
				[
					{
						"label": "Claim the strength",
						"outcome": "add_points",
						"grants_flag": "shrine_broken",
						"then_combat": "shrine_sentinels",
					}
				],
			),
			"con_pass": _st(
				_IMG_ECHOING_SHRINE,
				"Steady Breath",
				"You hold through the tremor until the hum becomes warmth instead of pain.",
				[
					{
						"label": "Take the blessing",
						"outcome": "heal_carry",
						"amount": 10,
						"arena_modifier": "spring_blessing",
						"then_combat": "shrine_sentinels",
					}
				],
			),
			"fail": _st(
				_IMG_ECHOING_SHRINE,
				"Backlash",
				"The shrine screams. Dust and splinters explode outward as hostile shapes answer the noise.",
				[
					{
						"label": "Brace and fight",
						"outcome": "combat",
						"fight_key": "shrine_backlash",
						"arena_modifier": "muddy_ground",
					}
				],
			),
		},
	}
	_events["evt_caravan_ambush"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CARAVAN_AMBUSH,
				"Caravan Ambush",
				"An overturned caravan burns in the road while raiders and hired steel clash in the smoke.",
				[
					{
						"label": "Escort the survivors",
						"outcome": "loot",
						"loot": [
							{"item_id": "rat_hide", "qty": 2},
							{"item_id": "minor_healing_potion", "qty": 1},
						],
						"then_combat": "caravan_raiders",
						"arena_modifier": "wards_active",
					},
					{
						"label": "Raid the wagons first",
						"outcome": "loot",
						"loot": [
							{"item_id": "bandit_cloth", "qty": 2},
							{"item_id": "iron_fragment", "qty": 1},
						],
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
						"then_combat": "caravan_raiders",
					},
					_cc("Avoid the chaos", "forest_medium"),
				],
			),
		},
	}
	_events["evt_mercenary_oath"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_MERCENARY_OATH,
				"Mercenary Oath",
				"Three old war-banners are planted at a crossroads: blade, shield, and chain-sigil. Each asks for loyalty in a different language.",
				[
					{
						"label": "Oath of the Blade (+1 point)",
						"outcome": "add_points",
						"grants_flag": "oath_blade",
						"arena_modifier": "flames",
						"then_combat": "oath_trial",
					},
					{
						"label": "Oath of the Shield (+12 HP carry)",
						"outcome": "heal_carry",
						"amount": 12,
						"grants_flag": "oath_shield",
						"arena_modifier": "spring_blessing",
						"then_combat": "oath_trial",
					},
					{
						"label": "Oath of the Sigil (+12 XP)",
						"outcome": "add_xp",
						"xp": 12,
						"grants_flag": "oath_sigil",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": -1,
						"then_combat": "oath_trial",
					},
				],
			),
		},
	}
	_events["evt_debt_collectors"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_DEBT_COLLECTORS,
				"Debt Collectors",
				"Armored collectors step from fog with chained ledgers and your name already written in red wax.",
				[
					{
						"label": "Pay 40 gold and pass",
						"outcome": "pay_gold",
						"cost": 40,
						"pass_next": "paid",
						"fail_next": "cant_pay",
					},
					{
						"label": "Challenge the claim (CON 4+)",
						"check": "CON",
						"threshold": 4,
						"pass_next": "win_arg",
						"fail_next": "cant_pay",
					},
					{
						"label": "Draw steel",
						"outcome": "combat",
						"fight_key": "debt_collectors",
						"counter_delta_key": "relic_stress",
						"counter_delta_value": 1,
					},
				],
			),
			"paid": _st(
				_IMG_DEBT_COLLECTORS,
				"Stamped",
				"The chain-ledger snaps shut. \"Paid for now.\" The road opens, but only because they permit it.",
				[_cc("Move on", "forest_soft")],
			),
			"win_arg": _st(
				_IMG_DEBT_COLLECTORS,
				"Technicality",
				"You force a wording loophole they hate. They retreat, promising to revisit the account.",
				[
					{
						"label": "Take their dropped purse",
						"outcome": "gold_gain",
						"amount": 20,
						"then_combat": "debt_collectors_tail",
					}
				],
			),
			"cant_pay": _st(
				_IMG_DEBT_COLLECTORS,
				"Defaulted",
				"No coin, no argument, no mercy. Chains hiss free and the collection turns physical.",
				[_cc("Fight to keep breathing", "debt_collectors")],
			),
		},
	}
	_events["evt_last_campfire"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_LAST_CAMPFIRE,
				"Last Campfire",
				"A lone fire burns at the edge of the final dark stretch. Beyond it, the road narrows toward whatever still waits.",
				[
					{
						"label": "Rest while you can",
						"outcome": "heal_carry",
						"amount": 14,
						"clears_flag": "blood_oak_theft",
						"then_combat": "campfire_scouts",
					},
					{
						"label": "Press on for momentum",
						"outcome": "add_xp",
						"xp": 14,
						"arena_modifier": "flames",
						"then_combat": "campfire_stalkers",
					},
					{
						"label": "Forage and break camp",
						"outcome": "gold_gain",
						"amount": 24,
						"then_combat": "campfire_scouts",
					},
				],
			),
		},
	}
	_events["evt_witch_debt"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Debt Comes Due",
				"The witch tracks the ring's whisper to you. Her smile says she already knows how this ends.",
				[
					{
						"label": "Pay in blood (-10 HP, end the debt)",
						"outcome": "heal_carry",
						"amount": -10,
						"clears_flag": "has_cursed_ring",
						"grants_flag": "ring_resolved",
						"arena_modifier": "spring_blessing",
						"next_step": "paid",
						"then_combat": "forest_soft",
					},
					{
						"label": "Refuse and keep the ring",
						"outcome": "combat",
						"fight_key": "swamp_witch",
						"arena_modifier": "wards_active",
					},
				],
			),
			"paid": _st(
				_IMG_CAMP,
				"Paid",
				"The witch takes blood, laughs, and vanishes. The ring goes cold.",
				[_cc("Move on", "forest_soft")],
			),
		},
	}
	_events["evt_ring_resolution"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Ring Resolution",
				"You find an old stone basin humming with ward-light. The ring thrashes against your skin.",
				[
					{
						"label": "Break the curse at the basin",
						"outcome": "add_points",
						"clears_flag": "has_cursed_ring",
						"grants_flag": "ring_resolved",
						"arena_modifier": "spring_blessing",
						"then_combat": "forest_medium",
					},
					_cc("Leave it unresolved", "forest_hard"),
				],
			),
		},
	}
	_events["evt_boss_king_forest"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_FOREST_BANDITS,
				"Group of Evil Bandits",
				"A coordinated bandit crew emerges from the trees: a shield-breaker, a veteran duelist, and a vicious spear runner. They are not here to negotiate.",
				[_cc("Break the ambush", "bandit_boss")],
			),
		},
	}
	_events["evt_boss_haunted"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_COMBAT1,
				"Haunted Clearing",
				"Fog closes in. Bells ring where no towers stand. The dead gather at your feet.",
				[_cc("Hold the clearing", "haunted_boss")],
			),
		},
	}
	_events["evt_boss_strange_man"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_COMBAT1,
				"The Strange Man",
				"He waited at the last treeline. \"You came farther than most,\" he says, drawing steel.",
				[_cc("Final duel", "strange_boss")],
			),
		},
	}
	_events["evt_boss_dragon"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_DRAGON,
				"The Ashen Dragon",
				"The forest opens into scorched stone. A dragon older than the road lifts its head, wings blotting out the moonlight.",
				[_cc("Face the true final boss", "dragon_final_boss")],
			),
		},
	}
	_events["evt_the_exile_two"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_EXILE_TWO,
				"Another Forsaken",
				"You find another exile at the edge of the road, coat torn and boots gone soft with mud. She studies you for a long second, then asks if you've got enough left in you to share.",
				[
					{"label": "Share your last ration", "outcome": "heal_carry", "amount": 8, "grants_flag": "fed_exile", "next_step": "b", "counter_delta_key": "kindness_events", "counter_delta_value": 1, "then_combat": "forest_soft"},
					{"label": "Keep moving", "outcome": "combat", "fight_key": "forest_default"},
					{"label": "Ask what she knows about the Accord", "outcome": "lore_shard", "shard_id": "lore_amnesty", "lore_text": "She says there was amnesty once, before the Memory Purges. Then mercy became paperwork, and paperwork became knives.", "xp": 20, "next_step": "c"},
				],
			),
			"b": _st(
				_IMG_THE_EXILE_TWO,
				"She Doesn't Smile, But",
				"She eats in silence, then tears a strip from her sleeve and marks a patrol route in charcoal on your map. \"Left fork after the dead pine. Less steel there.\"",
				[
					{"label": "Take the route", "outcome": "gold_gain", "amount": 15, "grants_flag": "exile_ally", "then_combat": "forest_soft"}
				],
			),
			"c": _st(
				_IMG_THE_EXILE_TWO,
				"Fragments",
				"\"They didn't just exile us,\" she says. \"They trained the world to forget us.\" The sentence sticks with you longer than the cold does.",
				[_cc("Move on quietly", "forest_default")],
			),
		},
	}
	_events["evt_the_rusted_shrine"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_RUSTED_SHRINE,
				"Rusted Shrine",
				"An iron saint stands crooked under ivy, one hand extended palm-up. The old offering bowl is empty except for a bent coin and rainwater.",
				[
					{"label": "Leave 10 gold", "outcome": "pay_gold", "cost": 10, "pass_next": "offered", "fail_next": "broke"},
					{"label": "Take the remaining coins", "outcome": "gold_gain", "amount": 8, "grants_flag": "shrine_robbed", "then_combat": "forest_cursed"},
					{"label": "Read the base inscription", "outcome": "lore_shard", "shard_id": "lore_iron_saint", "lore_text": "The carving says names are temporary but debts are forever.", "xp": 15, "then_combat": "forest_default"},
				],
			),
			"offered": _st(
				_IMG_THE_RUSTED_SHRINE,
				"Something Answers",
				"The coin sinks into the rust with a soft hiss. For a heartbeat the air feels warm; for the next, hostile.",
				[{"label": "The shrine feels charged — but you can't know if this god still listens", "roll_chance": 0.5, "roll_pass_next": "good", "roll_fail_next": "bad"}],
			),
			"good": _st(_IMG_THE_RUSTED_SHRINE, "Warmth", "Heat rolls through your ribs and settles in your hands. For once, the road gives something back.", [{"label": "Breathe it in", "outcome": "full_heal", "then_combat": "forest_soft"}]),
			"bad": _st(_IMG_THE_RUSTED_SHRINE, "Silence", "Nothing happens for several seconds. Then your knuckles ache like winter got under your skin.", [{"label": "Step back", "outcome": "heal_carry", "amount": -5, "then_combat": "forest_default"}]),
			"broke": _st(_IMG_THE_RUSTED_SHRINE, "Empty Pockets", "You pat your coat and come up with lint and stubbornness. The statue remains unimpressed.", [_cc("Move on", "forest_default")]),
		},
	}
	_events["evt_the_deserter"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_DESERTER,
				"The Deserter",
				"An Accord deserter holds up both hands before you can draw steel. He has patrol maps, a shaky voice, and no loyalty left to sell except the expensive kind.",
				[
					{"label": "Buy the schedule (30 gold)", "outcome": "pay_gold", "cost": 30, "pass_next": "paid", "fail_next": "cant"},
					{"label": "Take it by force (STR 3+)", "check": "STR", "threshold": 3, "pass_next": "force_ok", "fail_next": "force_fail"},
					_cc("Refuse. You owe nothing to this world's mercenaries.", "soldier_hard"),
				],
			),
			"paid": _st(_IMG_THE_DESERTER, "Marked Paths", "The map is detailed. You'll avoid one ambush tonight.", [{"label": "You know the road ahead", "outcome": "add_xp", "xp": 10, "grants_flags": ["has_patrol_map", "skip_next_combat"], "counter_delta_key": "intel_routes", "counter_delta_value": 1, "then_combat": "forest_soft"}]),
			"cant": _st(_IMG_THE_DESERTER, "No Credit", "\"Then we're both unlucky,\" he says, and reaches for the knife in his boot.", [_cc("Fight", "soldier_hard")]),
			"force_ok": _st(_IMG_THE_DESERTER, "Quick Work", "You disarm him before he can blink and rip the parchment from his sleeve. He's alive. Barely grateful.", [{"label": "Take the map and coin", "outcome": "gold_gain", "amount": 20, "grants_flags": ["has_patrol_map", "skip_next_combat"], "then_combat": "forest_soft"}]),
			"force_fail": _st(_IMG_THE_DESERTER, "Bad Angle", "He wasn't fast, but he was desperate, and desperate people make ugly openings.", [_cc("Survive the scramble", "soldier_hard")]),
		},
	}
	_events["evt_the_hollow_tree"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_HOLLOW_TREE,
				"The Hollow Tree",
				"The trunk is wide enough to stand inside. It smells like old resin, wet fur, and a little too much metal to be natural.",
				[
					{"label": "Reach in (blind)", "roll_chance": 0.6, "roll_pass_next": "safe", "roll_fail_next": "poisoned"},
					{"label": "Torch it first", "outcome": "combat", "fight_key": "fire_swarm", "grants_flag": "pending_hollow_torch_loot"},
					{"label": "Leave it", "outcome": "add_xp", "xp": 10, "then_combat": "forest_default"},
					{"label": "Smell it carefully first (CON 3+)", "check": "CON", "threshold": 3, "pass_next": "safe", "fail_next": "poisoned"},
				],
			),
			"safe": _st(_IMG_THE_HOLLOW_TREE, "Careful Hands", "You find a satchel wedged behind roots and avoid the nest by sheer patience.", [{"label": "Take the stash", "outcome": "chest_loot", "next_step": "open"}]),
			"poisoned": _st(_IMG_THE_HOLLOW_TREE, "Nest Bite", "Something stings your wrist from inside the trunk. By the time you pull back, your arm is numb and angry.", [{"label": "Shake it off", "outcome": "heal_carry", "amount": -15, "then_combat": "forest_default"}]),
			"open": _st(_IMG_CHEST_OPEN, "Split Bark", "Coins, twine, and dried blood. Whoever hid this never came back for it.", [_cc("Move on", "forest_soft")]),
		},
	}
	_events["evt_the_wolf_pack"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_WOLF_PACK,
				"Wolf Pack",
				"Three wolves spread out along the trail while a bigger one watches from a stump. They are not charging yet. You're being weighed.",
				[
					{"label": "Hold completely still", "check": "CON", "threshold": 2, "pass_next": "still_pass", "fail_next": "fight"},
					{"label": "Look the alpha in the eye", "check": "STR", "threshold": 4, "pass_next": "alpha_pass", "fail_next": "fight"},
					{"label": "Back away slowly", "outcome": "combat", "fight_key": "wolf_ambush"},
					{"label": "Speak to it", "next": "speak", "requires_flag": "feybound_class"},
				],
			),
			"still_pass": _st(_IMG_THE_WOLF_PACK, "Patience", "The alpha yawns, turns, and the others follow. You wait until the brush goes quiet before moving again.", [{"label": "Take the lesson", "outcome": "add_xp", "xp": 25, "then_combat": "forest_soft"}]),
			"alpha_pass": _st(_IMG_THE_WOLF_PACK, "Old Rules", "The alpha huffs once and steps aside. Behind the stump you find a torn satchel from someone less lucky.", [{"label": "Collect what's left", "outcome": "chest_loot", "next_step": "loot"}]),
			"loot": _st(_IMG_THE_WOLF_PACK, "Trail Cleared", "The pack is gone. The road isn't kinder, but it is open.", [_cc("Move on", "forest_soft")]),
			"speak": _st(_IMG_THE_WOLF_PACK, "Low Voices", "The wolves don't understand your words, but they understand the tone. They drift back into the trees.", [{"label": "Continue", "outcome": "heal_carry", "amount": 20, "grants_flag": "wolf_spared", "then_combat": "forest_soft"}]),
			"fight": _st(_IMG_THE_WOLF_PACK, "Snapped Tension", "A paw scrapes stone. The moment breaks and fur explodes forward.", [_cc("Fight the pack", "wolf_pack")]),
		},
	}
	_events["evt_the_crying_knight"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_CRYING_KNIGHT,
				"The Crying Knight",
				"A giant in full plate sits against a boulder, shoulders shaking. He sees you, sniffs, and says, \"I lost my horse.\"",
				[
					{"label": "Ask what happened", "next": "talk"},
					_cc("Walk past him", "grief_stricken_knight"),
					{"label": "Offer a drink (5 gold)", "outcome": "pay_gold", "cost": 5, "pass_next": "kind", "fail_next": "talk"},
				],
			),
			"talk": _st(_IMG_THE_CRYING_KNIGHT, "A Very Long Story", "\"Three days,\" he says. \"I tracked bandits, found nothing, and then lost the horse anyway.\" He points behind him. You hear chewing.", [{"label": "Help him look", "next": "horse"}, {"label": "That's rough. Keep walking. (STR 4+)", "check": "STR", "threshold": 4, "pass_next": "leave_ok", "fail_next": "leave_fail"}]),
			"kind": _st(_IMG_THE_CRYING_KNIGHT, "Sobriety", "He drinks, exhales once, and the panic leaves his face. \"You're decent,\" he says, like it's news.", [{"label": "Take his spare rations", "outcome": "heal_carry", "amount": 18, "grants_flag": "befriended_weeping_knight", "then_combat": "forest_soft"}]),
			"horse": _st(_IMG_THE_CRYING_KNIGHT, "Found It", "The horse is twenty feet away, eating grass and judging both of you.", [{"label": "Return triumphant", "outcome": "gold_gain", "amount": 25, "grants_flag": "befriended_weeping_knight", "next_step": "horse_xp"}]),
			"horse_xp": _st(_IMG_THE_CRYING_KNIGHT, "Round Trip", "He stares at the horse for five full seconds. \"I walked in circles.\"", [{"label": "Take the reward and leave", "outcome": "add_xp", "xp": 20, "then_combat": "forest_soft"}]),
			"leave_ok": _st(_IMG_THE_CRYING_KNIGHT, "No Incident", "You peel away before the conversation gets stranger.", [_cc("Move on", "forest_default")]),
			"leave_fail": _st(_IMG_THE_CRYING_KNIGHT, "Grabbed", "He lurches up and catches your sleeve, panic making him clumsy and dangerous.", [_cc("Break free", "grief_stricken_knight")]),
		},
	}
	_events["evt_the_fog_altar"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_FOG_ALTAR,
				"Fog Altar",
				"The fog spins in a perfect circle around a low stone table. Three candles wait unlit: black, white, and red wax that smells faintly of copper.",
				[
					{"label": "Light the black candle", "next": "b_void", "grants_flag": "void_touched"},
					{"label": "Light the white candle", "next": "b_light"},
					{"label": "Read the nameless book", "outcome": "lore_shard", "shard_id": "lore_founding_accord", "lore_text": "The Accord promised stability first, mercy second. Everyone remembers the first promise.", "xp": 30, "then_combat": "forest_default"},
					{"label": "Take the dagger", "outcome": "combat", "fight_key": "altar_guardian", "grants_flag": "pending_humming_dagger"},
				],
			),
			"b_void": _st(_IMG_THE_FOG_ALTAR, "The Black Flame", "The world goes quiet. Your wounds close, but something else opens.", [{"label": "Breathe through it", "outcome": "full_heal", "grants_flag": "shadowmarked", "then_combat": "forest_medium"}]),
			"b_light": _st(_IMG_THE_FOG_ALTAR, "The White Flame", "Warmth rises up your spine and a name almost returns to your tongue.", [{"label": "Hold onto it", "outcome": "heal_carry", "amount": 25, "next_step": "b_light_xp"}]),
			"b_light_xp": _st(_IMG_THE_FOG_ALTAR, "Fading Echo", "The feeling passes before you can keep it.", [{"label": "Keep moving", "outcome": "add_xp", "xp": 15, "then_combat": "forest_soft"}]),
		},
	}
	_events["evt_the_old_map"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_OLD_MAP,
				"Old Patrol Map",
				"A dead scout lies half-submerged in ditch water. His hand still clenches a map tube with Accord wax on the cap.",
				[
					{"label": "Take the map", "outcome": "combat", "fight_key": "forest_soft", "grants_flag": "has_old_map"},
					{"label": "Search the body too", "outcome": "chest_loot", "next_step": "search_done"},
					{"label": "Leave the dead in peace", "outcome": "add_xp", "xp": 10, "counter_delta_key": "kindness_events", "counter_delta_value": 1, "then_combat": "forest_default"},
				],
			),
			"search_done": _st(_IMG_THE_OLD_MAP, "Pocket Weight", "You find coin and a cheap charm. Something whistles in the trees.", [{"label": "Risk lingering", "roll_chance": 0.5, "roll_pass_next": "search_safe", "roll_fail_next": "search_raid"}]),
			"search_safe": _st(_IMG_THE_OLD_MAP, "Quiet", "No one comes. You move on before luck changes its mind.", [_cc("Leave quickly", "forest_soft")]),
			"search_raid": _st(_IMG_THE_OLD_MAP, "Scavengers", "Boots scrape bark behind you. Too late to leave quietly now.", [_cc("Fight them off", "scavenger_raid")]),
		},
	}
	_events["evt_the_gambler_camp"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_GAMBLER_CAMP,
				"Gambler Camp",
				"Three exiles wave you over to a fire and a dice bowl. \"No tricks,\" one says. \"Just bad odds and worse luck.\"",
				[
					{"label": "Play one round (10 gold)", "outcome": "pay_gold", "cost": 10, "pass_next": "gamble", "fail_next": "broke"},
					{"label": "Watch and pick a pocket", "check": "CON", "threshold": 3, "pass_next": "pick_ok", "fail_next": "pick_fail"},
					{"label": "Tell them about the Accord patrols", "requires_flag": "has_patrol_map", "outcome": "gold_gain", "amount": 20, "next_step": "patrol_xp"},
					{"label": "Join the fire for warmth only", "outcome": "heal_carry", "amount": 10, "next_step": "warm_xp"},
				],
			),
			"gamble": _st(_IMG_THE_GAMBLER_CAMP, "Dice Roll", "The die tumbles once, twice, then settles crooked against the bowl edge. Everyone leans in.", [{"label": "Call high (STR 3+)", "check": "STR", "threshold": 3, "pass_next": "win", "fail_next": "lose"}]),
			"win": _st(_IMG_THE_GAMBLER_CAMP, "Clean Win", "You scoop the pot before they can change their minds.", [{"label": "Take the winnings", "outcome": "gold_gain", "amount": 30, "then_combat": "forest_medium"}]),
			"lose": _st(_IMG_THE_GAMBLER_CAMP, "Bad Beat", "The camp laughs with the kind of sympathy that still counts your money first.", [_cc("Move on", "forest_default")]),
			"pick_ok": _st(_IMG_THE_GAMBLER_CAMP, "Light Fingers", "You lift a purse while the loudest gambler argues with his own dice.", [{"label": "Slip away", "outcome": "gold_gain", "amount": 15, "then_combat": "forest_soft"}]),
			"pick_fail": _st(_IMG_THE_GAMBLER_CAMP, "Caught", "A hand clamps your wrist mid-reach. \"Wrong game,\" the owner says.", [_cc("Fight angry gamblers", "angry_gamblers")]),
			"patrol_xp": _st(_IMG_THE_GAMBLER_CAMP, "Useful Rumors", "The camp goes quiet while you trace patrol routes in ash. They pay for good intelligence.", [{"label": "Take your cut", "outcome": "add_xp", "xp": 20, "then_combat": "forest_soft"}]),
			"warm_xp": _st(_IMG_THE_GAMBLER_CAMP, "Shared Fire", "No cards. No tricks. Just heat and tired jokes from people who should know better.", [{"label": "Rest and move", "outcome": "add_xp", "xp": 10, "then_combat": "forest_soft"}]),
			"broke": _st(_IMG_THE_GAMBLER_CAMP, "No Stake", "\"Come back when your pockets make noise,\" they tell you.", [_cc("Move on", "forest_default")]),
		},
	}
	_events["evt_the_forsaken_message"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_FORSAKEN_MESSAGE,
				"Stone Message",
				"Carved into a roadside stone: \"Walk east at dawn. Tell no one.\" Under it, a newer answer: \"I did. Nothing there.\"",
				[
					{"label": "Walk east", "counter_key": "dawn_walks", "counter_threshold": 1, "counter_below_next": "east", "counter_at_least_next": "east_repeat"},
					{"label": "Add your own line", "outcome": "add_xp", "xp": 10, "grants_flag": "left_message", "then_combat": "forest_default"},
					{"label": "Ignore it", "outcome": "add_xp", "xp": 5, "then_combat": "forest_default"},
				],
			),
			"east": _st(_IMG_THE_FORSAKEN_MESSAGE, "Buried Cache", "At dawn you find an old camp ring and a cache under cold ash. Whoever wrote the first line wasn't lying to everyone.", [{"label": "Pocket what you can", "outcome": "chest_loot", "counter_delta_key": "dawn_walks", "counter_delta_value": 1, "next_step": "east_done"}]),
			"east_done": _st(_IMG_THE_FORSAKEN_MESSAGE, "Tracks Fading", "Whatever happened here, it happened a long time ago.", [_cc("Head back to the road", "forest_soft")]),
			"east_repeat": _st(_IMG_THE_FORSAKEN_MESSAGE, "Nothing Again", "You've walked east before. Same silence, same cold stones, same empty ground.", [_cc("Return to the trail", "forest_default")]),
		},
	}
	_events["evt_the_road_remembers"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Roadside Echo",
				"{echo_line}",
				[
					{"label": "Stand there a moment", "outcome": "add_xp", "xp": 12, "then_combat": "forest_soft"},
					{"label": "Keep walking", "outcome": "add_xp", "xp": 6, "then_combat": "forest_default"},
				],
			),
		},
	}
	_events["evt_the_exile_returns"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_EXILE_RETURNS,
				"Exile Returns",
				"She steps out of the fog with a new scar and steadier eyes. \"I said I wouldn't forget,\" she says, handing you a cloth bundle.",
				[
					{"label": "Take the gift", "outcome": "loot", "loot": [{"item_id": "exile_token", "qty": 1}], "grants_flag": "exile_knows_your_goal", "then_combat": "forest_medium"},
				],
			),
		},
	}
	_events["evt_the_traitor_merchant"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_TRAITOR_MERCHANT,
				"Traitor Merchant",
				"The merchant is too cheerful. The prices are too good. You've been in the wilds long enough to know something is wrong.",
				[
					{"label": "Shop normally", "outcome": "shop", "shop_preset": "mixed", "grants_flag": "trusted_merchant"},
					{"label": "Confront them (STR 4+)", "check": "STR", "threshold": 4, "pass_next": "confess", "fail_next": "fight"},
					{"label": "You eat nothing from their cart (CON 3+)", "check": "CON", "threshold": 3, "pass_next": "careful", "fail_next": "shop_anyway"},
				],
			),
			"confess": _st(_IMG_THE_TRAITOR_MERCHANT, "Cracked Smile", "The smile drops. They admit they expected easier marks and shove a bonus trinket across the table to buy your silence.", [{"label": "Take bonus and browse", "outcome": "loot", "loot": [{"item_id": "minor_healing_potion", "qty": 1}], "next_step": "shop_discount"}]),
			"shop_discount": _st(_IMG_THE_TRAITOR_MERCHANT, "Business Continues", "The merchant keeps glancing at the tree line while pretending nothing happened.", [{"label": "Open the stall", "outcome": "shop", "shop_preset": "mixed", "grants_flag": "confronted_merchant"}]),
			"fight": _st(_IMG_THE_TRAITOR_MERCHANT, "No More Smiling", "The merchant whistles once and armed escorts step out from behind the cart.", [_cc("Fight the guards", "merchant_guard")]),
			"careful": _st(_IMG_THE_TRAITOR_MERCHANT, "Paranoid Pays", "You touch nothing, drink nothing, and notice powder on one ration bundle that was never meant for you.", [{"label": "Take the lesson and shop", "outcome": "add_xp", "xp": 20, "next_step": "shop_anyway"}]),
			"shop_anyway": _st(_IMG_THE_TRAITOR_MERCHANT, "Coin Over Comfort", "Whatever this merchant is, coin still spends the same.", [{"label": "Browse anyway", "outcome": "shop", "shop_preset": "mixed"}]),
		},
	}
	_events["evt_the_bone_road"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_BONE_ROAD,
				"Bone Road",
				"The road is paved with skulls - animal mostly, but not only. Someone spent weeks making sure you noticed.",
				[
					_cc("Press on quickly", "bone_road_sentinel"),
					{"label": "Destroy the skulls", "outcome": "combat", "fight_key": "bone_road_sentinel", "grants_flag": "broke_the_ward"},
					{"label": "Walk around (20 gold)", "outcome": "pay_gold", "cost": 20, "pass_next": "around", "fail_next": "too_broke"},
					{"label": "Touch one and listen", "requires_flag": "shadowmarked", "outcome": "lore_shard", "shard_id": "lore_bone_road_ward", "lore_text": "The ward was made to keep armies out. It learned to keep names out too.", "xp": 35, "grants_flags": ["understood_the_ward", "skip_next_combat"], "then_combat": "forest_default"},
				],
			),
			"around": _st(_IMG_THE_BONE_ROAD, "Long Detour", "The detour costs coin and daylight, but leaves the ward untouched.", [{"label": "Keep moving", "outcome": "add_xp", "xp": 15, "grants_flag": "skip_next_combat", "then_combat": "forest_default"}]),
			"too_broke": _st(_IMG_THE_BONE_ROAD, "No Alternate Path", "You don't have enough coin to buy extra miles.", [_cc("Take the bone road anyway", "bone_road_sentinel")]),
		},
	}
	_events["evt_the_sleeping_giant"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_SLEEPING_GIANT,
				"Sleeping Giant",
				"Fifteen feet of moss and stone breathes in the middle of the path, so slowly the grass has grown over its feet.",
				[
					{"label": "Sneak past (CON 3+)", "check": "CON", "threshold": 3, "pass_next": "sneak_ok", "fail_next": "wake_fight"},
					{"label": "Climb its shoulder and look around", "next": "vantage"},
					_cc("Poke it with a stick", "enraged_giant"),
					{"label": "Leave an offering (15 gold)", "outcome": "pay_gold", "cost": 15, "pass_next": "offering_ok", "fail_next": "offering_fail"},
				],
			),
			"sneak_ok": _st(_IMG_THE_SLEEPING_GIANT, "Silent Steps", "You pass without waking it. Even your heartbeat seems quieter after.", [{"label": "Take the free passage", "outcome": "add_xp", "xp": 20, "grants_flag": "skip_next_combat", "then_combat": "forest_default"}]),
			"wake_fight": _st(_IMG_THE_SLEEPING_GIANT, "Stone Eyes Open", "Its eyes crack open like breaking slate. The road starts to shake.", [_cc("Fight the enraged giant", "enraged_giant")]),
			"vantage": _st(_IMG_THE_SLEEPING_GIANT, "High Ground", "From the giant's shoulder, you map the next stretch of road in one sweep.", [{"label": "Use the vantage", "outcome": "add_xp", "xp": 20, "grants_flags": ["used_giant_vantage", "skip_next_combat"], "then_combat": "forest_default"}]),
			"offering_ok": _st(_IMG_THE_SLEEPING_GIANT, "Stone Blessing", "It shifts but does not wake. The air grows heavier, and somehow safer.", [{"label": "Take the blessing", "outcome": "add_xp", "xp": 25, "grants_flags": ["giant_blessing", "skip_next_combat"], "then_combat": "forest_default"}]),
			"offering_fail": _st(_IMG_THE_SLEEPING_GIANT, "Empty Hands", "You pat your coin purse and come up short.", [_cc("Back away carefully", "forest_default")]),
		},
	}
	_events["evt_the_accord_messenger"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_ACCORD_MESSENGER,
				"Accord Messenger",
				"A young courier in Accord blue nearly runs into you. He freezes when he sees your gear. His hand drifts toward the satchel at his hip.",
				[
					{"label": "Let him go", "outcome": "add_xp", "xp": 20, "grants_flag": "spared_messenger", "counter_delta_key": "kindness_events", "counter_delta_value": 1, "then_combat": "forest_soft"},
					{"label": "Rob him and run", "outcome": "gold_gain", "amount": 20, "grants_flag": "robbed_messenger", "then_combat": "forest_medium"},
					{"label": "Kill the witness", "outcome": "gold_gain", "amount": 30, "grants_flag": "killed_messenger", "counter_delta_key": "dark_choices", "counter_delta_value": 1, "then_combat": "forest_hard"},
				],
			),
		},
	}
	_events["evt_the_architect_prophecy"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_ARCHITECT_PROPHECY,
				"Architect Prophecy",
				"Found on a dead Forsaken: a letter from \"The Architect.\" \"They will reach the Third Road. One of you will stop them there. I don't care which.\"",
				[
					{"label": "Read it slowly", "outcome": "lore_shard", "shard_id": "lore_architect_prophecy", "lore_text": "The Architect predicts your arrival at the Third Road and treats every exile as a disposable stopper.", "xp": 30, "grants_flag": "knows_the_architect", "then_combat": "forest_soft"},
					{"label": "Burn it", "outcome": "add_xp", "xp": 15, "grants_flag": "burned_prophecy", "then_combat": "forest_default"},
					{"label": "Keep it", "outcome": "add_xp", "xp": 20, "grants_flag": "carries_the_prophecy", "then_combat": "forest_default"},
				],
			),
		},
	}
	_events["evt_the_mirror_pool"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_MIRROR_POOL,
				"Mirror Pool",
				"The water is flat as glass. Your reflection blinks a heartbeat late and mouths a name you haven't heard since before the Forsaking.",
				[
					{"label": "Answer it", "outcome": "full_heal", "grants_flag": "acknowledged_self", "then_combat": "forest_medium"},
					{"label": "Deny it", "outcome": "add_xp", "xp": 40, "grants_flag": "denied_self", "then_combat": "forest_hard"},
					{"label": "Walk away before it speaks again", "outcome": "add_xp", "xp": 10, "then_combat": "forest_default"},
				],
			),
		},
	}
	_events["evt_the_knight_again"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_KNIGHT_AGAIN,
				"The Knight Again",
				"He's still on the road. New horse. He waves like you're old friends, which somehow you are.",
				[
					{"label": "\"That's... fine.\"", "outcome": "heal_carry", "amount": 20, "next_step": "xp"},
					{"label": "Ask him to stop talking about you", "next": "quiet"},
				],
			),
			"xp": _st(_IMG_THE_KNIGHT_AGAIN, "Emergency Pouch", "He tosses you the horse's emergency saddle pouch with a grin that suggests this is very normal behavior.", [{"label": "Take it and move on", "outcome": "add_xp", "xp": 25, "then_combat": "forest_soft"}]),
			"quiet": _st(_IMG_THE_KNIGHT_AGAIN, "Stealth", "He nods solemnly. \"Right. Stealth.\" Then he says it loud enough for the trees to hear.", [{"label": "Carry on", "outcome": "add_xp", "xp": 10, "then_combat": "forest_default"}]),
		},
	}
	_events["evt_the_name_eater_prelude"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_NAME_EATER_PRELUDE,
				"Name-Eater Prelude",
				"You finally see it in full: an engine of glass and law-iron drinking threads of light and filing them into silence. So this is what unmade you.",
				[
					{"label": "Study the machine", "outcome": "lore_shard", "shard_id": "lore_name_eater", "lore_text": "The Name-Eater was built to stabilize memory. Then the Accord discovered what else it could erase.", "xp": 50, "then_combat": "forest_medium"},
					{"label": "Try to sabotage from afar (STR 5+)", "check": "STR", "threshold": 5, "pass_next": "sabotage_ok", "fail_next": "sabotage_fail"},
					{"label": "Touch the absence directly", "outcome": "heal_carry", "amount": -20, "then_combat": "forest_hard"},
				],
			),
			"sabotage_ok": _st(_IMG_DRAGON, "Hairline Fracture", "A single support rune cracks. Not enough to stop the machine — enough to make it stutter.", [{"label": "Take the opening", "outcome": "add_xp", "xp": 30, "grants_flag": "name_eater_weakened", "then_combat": "forest_medium"}]),
			"sabotage_fail": _st(_IMG_DRAGON, "It Notices", "The rune flares and lashes back through the air. Your teeth ring from the impact.", [{"label": "Brace for retaliation", "outcome": "heal_carry", "amount": -8, "grants_flag": "name_eater_alerted", "then_combat": "forest_hard"}]),
		},
	}
	_events["evt_your_message_found"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_CAMP,
				"Your Message Found",
				"Your old carving has an answer now: \"I found this. I kept walking. - Z.\" The letters are fresh enough that the dust hasn't settled in them.",
				[
					{"label": "Add one last line", "outcome": "add_xp", "xp": 30, "then_combat": "forest_soft"},
					{"label": "Leave it untouched", "outcome": "add_xp", "xp": 15, "then_combat": "forest_default"},
				],
			),
		},
	}
	_events["evt_the_last_exile"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_LAST_EXILE,
				"The Last Exile",
				"She's waiting at the final gate. \"I followed you,\" she says. \"I know what you're trying to do. I'm coming anyway.\"",
				[
					{"label": "Fight together", "outcome": "heal_carry", "amount": 20, "next_step": "resolve"},
					{"label": "Ask her to stay back", "outcome": "add_xp", "xp": 25, "then_combat": "forest_default"},
				],
			),
			"resolve": _st(_IMG_THE_LAST_EXILE, "Shared Resolve", "You split rations, sharpen steel, and walk the last stretch side by side.", [{"label": "To the final road", "outcome": "add_xp", "xp": 30, "then_combat": "forest_soft"}]),
		},
	}
	_events["evt_the_accord_reckoning"] = {
		"start": "a",
		"steps": {
			"a": _st(
				_IMG_THE_ACCORD_RECKONING,
				"Accord Reckoning",
				"A sealed door bars the final chamber. Above it: ONLY THOSE WHO REMEMBER THEMSELVES MAY ENTER. The words feel less like law and more like accusation.",
				[
					{"label": "Reclaim your name", "outcome": "run_end", "end_message": "You speak your stolen name out loud. The lock answers. The road still hurts, but it no longer forgets you."},
					{"label": "Destroy the Accord", "outcome": "run_end", "end_message": "You shatter the seal and the old laws with it. The world remembers too much, too fast, and none of it is clean."},
					{"label": "Force the gate and keep fighting", "outcome": "combat", "fight_key": "dragon_final_boss"},
				],
			),
		},
	}
