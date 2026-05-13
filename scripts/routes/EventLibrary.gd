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
		_w("evt_witch_debt", 8, "Debt Comes Due", "The witch remembers the ring.", _IMG_WITCH_DEBT, 0, {"act": 2, "category": "story", "requires_flag": "has_cursed_ring", "arc_id": "forest_debt"}),
		_w("evt_ring_resolution", 6, "Ring Resolution", "Settle the ring's debt before it settles yours.", _IMG_RING_RESOLUTION, 0, {"act": 2, "category": "story", "requires_flag": "has_cursed_ring", "once_per_run": true, "arc_id": "forest_debt"}),
		_w("evt_relic_smuggler", 6, "Relic Smuggler", "A smuggler carries forbidden relic stock through the trees.", _IMG_RELIC_SMUGGLER, 0, {"act": 2, "category": "risk", "arc_id": "relic_arc"}),
		_w("evt_echoing_shrine", 7, "Echoing Shrine", "A shrine hums in tones that test your body.", _IMG_ECHOING_SHRINE, 0, {"act": 2, "category": "story"}),
		_w("evt_caravan_ambush", 6, "Caravan Ambush", "Wagons burn while raiders close in.", _IMG_CARAVAN_AMBUSH, 0, {"act": 2, "category": "combat_only"}),
		_w("evt_man_suit", 6, "Man in a Suit", "A strange man in a suit. He seems to offer something.", _IMG_MAN_SUIT, 0, {"act": 3, "category": "story"}),
		_w("evt_king_forest", 7, "King Of The Forest", "A self-proclaimed \"king of the forest\" stands in the distance.", _IMG_KING_FOREST, 0, {"act": 3, "category": "subclass", "once_per_run": true}),
		_w("evt_strange_man", 7, "Strange Man", "A man blocks the road with a calm threat.", _IMG_COMBAT1, 0, {"act": 3, "category": "combat_only"}),
		_w("evt_mercenary_oath", 6, "Mercenary Oath", "Three banners offer three different creeds.", _IMG_MERCENARY_OATH, 0, {"act": 3, "category": "story", "once_per_run": true}),
		_w("evt_debt_collectors", 7, "Debt Collectors", "Ledger-keepers demand what the road says you owe.", _IMG_DEBT_COLLECTORS, 0, {"act": 3, "category": "risk", "requires_flag": "has_cursed_ring", "arc_id": "forest_debt"}),
		_w("evt_last_campfire", 7, "Last Campfire", "A final rest asks whether you want safety or momentum.", _IMG_LAST_CAMPFIRE, 0, {"act": 3, "category": "story", "once_per_run": true}),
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
