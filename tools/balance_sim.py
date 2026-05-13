#!/usr/bin/env python3
"""
Coarse full-run balance simulation for Path of the Forsaken.

This models:
- Combat chain across acts and bosses
- Loot drops by enemy sprite-type loot table mapping
- Camp auto-heal + optional rest heal
- Crafting from collected materials
- Event/shop purchases and auto-equip upgrades
- Consumable potion usage in combat

It is intentionally approximate (not a byte-for-byte reimplementation of GDScript),
but it is data-driven from this repo's items/loot tables and suitable for tuning passes.
"""

from __future__ import annotations

import math
import random
import re
from dataclasses import dataclass, field
from pathlib import Path
from typing import Dict, List, Tuple


ROOT = Path(__file__).resolve().parents[1]
ITEM_DIR = ROOT / "resources" / "items"
LOOT_TABLE_DIR = ROOT / "resources" / "loot" / "tables"
ENEMY_POOL_PATH = ROOT / "scripts" / "manager" / "EnemyPool.gd"
EVENT_LIB_PATH = ROOT / "scripts" / "routes" / "EventLibrary.gd"
CRAFT_PATH = ROOT / "scripts" / "data" / "CraftingRecipes.gd"


@dataclass
class Item:
    item_id: str
    kind: int
    slot: int
    price: int = 0
    str_bonus: int = 0
    con_bonus: int = 0
    max_hp_bonus: int = 0
    base_damage_bonus: int = 0
    block_chance_bonus: float = 0.0
    block_reduction_bonus: float = 0.0
    heal_flat: int = 0
    heal_pct: float = 0.0


@dataclass
class Enemy:
    name: str
    hp: float
    dmg: float
    block_chance: float
    block_dr: float
    skill_mult: float
    sprite_type: str
    gold: int


@dataclass
class RunState:
    hp: float = 65.0
    str_stat: int = 0
    con_stat: int = 0
    gold: int = 0
    level: int = 1
    xp: int = 0
    inv: Dict[str, int] = field(default_factory=dict)
    mats: Dict[str, int] = field(default_factory=dict)
    equip: Dict[str, str] = field(default_factory=lambda: {
        "helmet": "",
        "chestpiece": "",
        "leggings": "",
        "boots": "",
        "weapon": "",
        "charm_1": "",
        "charm_2": "",
        "charm_3": "",
    })


SLOT_MAP = {
    1: "helmet",
    2: "chestpiece",
    3: "leggings",
    4: "boots",
    5: "weapon",
    6: "charm_1",
}

XP_TO_LEVEL = [0, 0, 7, 15, 25, 35, 50, 70, 90, 120, 150]

SHOP_PRESETS = {
    "trapper_camp": [("minor_healing_potion", 42), ("forest_taco", 16), ("bandit_cloth", 18), ("rat_hide", 12)],
    "potions": [("minor_healing_potion", 45), ("healing_potion", 85)],
    "weapons": [("simple_sword", 80), ("bandit_dagger", 60)],
    "charms": [("slime_earring", 40), ("gemstone_tuning_fork", 120)],
    "black_market": [("iron_chestplate", 200), ("minor_healing_potion", 70)],
    "guild": [("worn_boots", 35), ("iron_leggings", 110), ("minor_healing_potion", 40)],
}

ACT_SHOP_WEIGHTS = {
    1: [("trapper_camp", 0.30), ("potions", 0.35), ("weapons", 0.35)],
    2: [("trapper_camp", 0.25), ("potions", 0.30), ("charms", 0.25), ("black_market", 0.20)],
    3: [("potions", 0.35), ("guild", 0.35), ("black_market", 0.30)],
}


def parse_tres(path: Path) -> Dict[str, str]:
    data: Dict[str, str] = {}
    for raw in path.read_text().splitlines():
        line = raw.strip()
        if not line or line.startswith("["):
            continue
        if "=" not in line:
            continue
        k, v = line.split("=", 1)
        data[k.strip()] = v.strip()
    return data


def to_num(v: str) -> float:
    try:
        return float(v)
    except Exception:
        return 0.0


def load_items() -> Dict[str, Item]:
    items: Dict[str, Item] = {}
    for path in ITEM_DIR.rglob("*.tres"):
        d = parse_tres(path)
        item_id = d.get("item_id", "").strip('"')
        if not item_id:
            continue
        items[item_id] = Item(
            item_id=item_id,
            kind=int(to_num(d.get("item_kind", "0"))),
            slot=int(to_num(d.get("equip_slot", "0"))),
            str_bonus=int(to_num(d.get("str_bonus", "0"))),
            con_bonus=int(to_num(d.get("con_bonus", "0"))),
            max_hp_bonus=int(to_num(d.get("max_hp_bonus", "0"))),
            base_damage_bonus=int(to_num(d.get("base_damage_bonus", "0"))),
            block_chance_bonus=to_num(d.get("block_chance_bonus", "0.0")),
            block_reduction_bonus=to_num(d.get("block_reduction_bonus", "0.0")),
            heal_flat=int(to_num(d.get("heal_flat", "0"))),
            heal_pct=to_num(d.get("heal_percent_of_max", "0.0")),
        )
    return items


def load_loot_tables() -> Dict[str, Tuple[float, int, List[Tuple[str, int, int, int]]]]:
    out: Dict[str, Tuple[float, int, List[Tuple[str, int, int, int]]]] = {}
    for p in LOOT_TABLE_DIR.glob("*.tres"):
        txt = p.read_text()
        chance_m = re.search(r"drop_chance\s*=\s*([0-9.]+)", txt)
        max_rolls_m = re.search(r"max_rolls\s*=\s*([0-9]+)", txt)
        chance = float(chance_m.group(1)) if chance_m else 0.7
        max_rolls = int(max_rolls_m.group(1)) if max_rolls_m else 1
        entries: List[Tuple[str, int, int, int]] = []
        for block in re.findall(r"\{(.*?)\}", txt, flags=re.S):
            item = re.search(r'"item_id":\s*"([^"]+)"', block)
            wt = re.search(r'"weight":\s*([0-9]+)', block)
            mn = re.search(r'"min_qty":\s*([0-9]+)', block)
            mx = re.search(r'"max_qty":\s*([0-9]+)', block)
            if item and wt and mn and mx:
                entries.append((item.group(1), int(wt.group(1)), int(mn.group(1)), int(mx.group(1))))
        out[p.stem.replace("_table", "")] = (chance, max_rolls, entries)
    return out


def load_recipes() -> List[Tuple[str, Dict[str, int]]]:
    txt = CRAFT_PATH.read_text()
    results: List[Tuple[str, Dict[str, int]]] = []
    for block in re.findall(r"\{(.*?)\}", txt, flags=re.S):
        item = re.search(r'"item_id":\s*"([^"]+)"', block)
        req_block = re.search(r'"requirements":\s*\{([^}]+)\}', block, flags=re.S)
        if not item or not req_block:
            continue
        req: Dict[str, int] = {}
        for k, v in re.findall(r'"([^"]+)":\s*([0-9]+)', req_block.group(1)):
            req[k] = int(v)
        if req:
            results.append((item.group(1), req))
    return results


def parse_dragon_stats() -> Tuple[int, int]:
    txt = ENEMY_POOL_PATH.read_text()
    m = re.search(
        r'"dragon_final_boss"\s*:\s*out\.append\(\s*\{\s*"name":\s*"Ancient Ashen Dragon",\s*"hp":\s*([0-9]+),\s*"dmg":\s*([0-9]+)',
        txt,
        flags=re.S,
    )
    if not m:
        return 190, 8
    return int(m.group(1)), int(m.group(2))


def map_loot_key(name: str, sprite_type: str) -> str:
    n = name.lower()
    s = sprite_type.lower()
    if "forsaken lord" in n:
        return "boss"
    if s in ["goblin"]:
        return "goblin"
    if s in ["thug", "archer", "bandit_captain", "bandit_brute", "bandit_lancer"]:
        return "bandit"
    if s in ["spider", "wolf", "thorn_beast", "stream_wisp"]:
        return "beast"
    if s in ["skeleton"]:
        return "skeleton"
    if s in ["orc", "troll", "rock_golem", "colossus", "oath_champion"]:
        return "warrior"
    if s in ["mage", "witch"]:
        return "mystic"
    if s in ["assassin", "death_knight", "boss", "haunted_boss_ref", "strange_man_ref", "dragon"]:
        return "cultist" if s != "dragon" else "boss"
    return "beast"


def equip_score(it: Item) -> float:
    return (
        it.str_bonus * 2.7
        + it.con_bonus * 2.1
        + it.base_damage_bonus * 2.4
        + it.max_hp_bonus * 0.22
        + it.block_reduction_bonus * 18.0
        + it.block_chance_bonus * 10.0
    )


def calc_bonuses(state: RunState, items: Dict[str, Item]) -> Dict[str, float]:
    b = dict(str_bonus=0, con_bonus=0, max_hp_bonus=0, base_damage_bonus=0, block_chance_bonus=0.0, block_reduction_bonus=0.0)
    for item_id in state.equip.values():
        if not item_id:
            continue
        it = items.get(item_id)
        if not it:
            continue
        b["str_bonus"] += it.str_bonus
        b["con_bonus"] += it.con_bonus
        b["max_hp_bonus"] += it.max_hp_bonus
        b["base_damage_bonus"] += it.base_damage_bonus
        b["block_chance_bonus"] += it.block_chance_bonus
        b["block_reduction_bonus"] += it.block_reduction_bonus
    return b


def max_hp(state: RunState, items: Dict[str, Item]) -> float:
    b = calc_bonuses(state, items)
    return 65 + (state.con_stat + b["con_bonus"]) * 5 + b["max_hp_bonus"]


def player_damage(state: RunState, items: Dict[str, Item]) -> float:
    b = calc_bonuses(state, items)
    return 7 + (state.str_stat + b["str_bonus"]) * 2 + b["base_damage_bonus"]


def player_defense(state: RunState, items: Dict[str, Item]) -> Tuple[float, float]:
    b = calc_bonuses(state, items)
    con_total = state.con_stat + b["con_bonus"]
    block_chance = min(0.05 + b["block_chance_bonus"], 0.95)
    block_dr = min(0.50 + con_total * 0.02 + b["block_reduction_bonus"], 0.90)
    return block_chance, block_dr


def add_item(state: RunState, item_id: str, qty: int, items: Dict[str, Item]) -> None:
    it = items.get(item_id)
    if not it:
        return
    target = state.mats if it.kind == 1 else state.inv
    target[item_id] = target.get(item_id, 0) + qty


def maybe_equip_upgrades(state: RunState, items: Dict[str, Item]) -> None:
    # Weapons/armor/charm auto-equip if better score.
    for item_id, qty in list(state.inv.items()):
        if qty <= 0:
            continue
        it = items.get(item_id)
        if not it or it.kind != 0 or it.slot == 0:
            continue
        slot = SLOT_MAP.get(it.slot, "")
        if not slot:
            continue
        target_slots = [slot] if slot != "charm_1" else ["charm_1", "charm_2", "charm_3"]
        # choose weakest slot for charms
        best_target = None
        best_gain = -999.0
        for sl in target_slots:
            cur_id = state.equip.get(sl, "")
            cur = items.get(cur_id) if cur_id else None
            gain = equip_score(it) - (equip_score(cur) if cur else 0.0)
            if gain > best_gain:
                best_gain = gain
                best_target = sl
        if best_target and best_gain > 0.1:
            # unequip old
            old = state.equip.get(best_target, "")
            if old:
                state.inv[old] = state.inv.get(old, 0) + 1
            state.equip[best_target] = item_id
            state.inv[item_id] -= 1
            if state.inv[item_id] <= 0:
                state.inv.pop(item_id, None)


def craft_best(state: RunState, items: Dict[str, Item], recipes: List[Tuple[str, Dict[str, int]]]) -> None:
    crafted = True
    while crafted:
        crafted = False
        candidates: List[Tuple[float, str, Dict[str, int]]] = []
        for item_id, req in recipes:
            if any(state.mats.get(k, 0) < v for k, v in req.items()):
                continue
            it = items.get(item_id)
            if not it:
                continue
            score = equip_score(it)
            if score > 0.0:
                candidates.append((score, item_id, req))
        if not candidates:
            break
        candidates.sort(reverse=True)
        _, item_id, req = candidates[0]
        for k, v in req.items():
            state.mats[k] = state.mats.get(k, 0) - v
            if state.mats[k] <= 0:
                state.mats.pop(k, None)
        add_item(state, item_id, 1, items)
        maybe_equip_upgrades(state, items)
        crafted = True


def choose_shop_preset(act: int, rng: random.Random) -> str:
    rows = ACT_SHOP_WEIGHTS.get(act, ACT_SHOP_WEIGHTS[1])
    roll = rng.random()
    acc = 0.0
    for preset, w in rows:
        acc += w
        if roll <= acc:
            return preset
    return rows[-1][0]


def do_shop(state: RunState, act: int, items: Dict[str, Item], rng: random.Random) -> None:
    preset = choose_shop_preset(act, rng)
    listing = SHOP_PRESETS[preset]
    # Buy best affordable equipment first, then potions.
    scored: List[Tuple[float, str, int]] = []
    for item_id, price in listing:
        it = items.get(item_id)
        if not it:
            continue
        if it.kind == 0:
            scored.append((equip_score(it), item_id, price))
    scored.sort(reverse=True)
    for score, item_id, price in scored:
        if score <= 0:
            continue
        if state.gold >= price:
            state.gold -= price
            add_item(state, item_id, 1, items)
            maybe_equip_upgrades(state, items)
    # potion policy
    potion_candidates = [row for row in listing if row[0] in ("minor_healing_potion", "healing_potion")]
    potion_candidates.sort(key=lambda r: r[1])  # cheaper first
    while potion_candidates:
        bought = False
        for item_id, price in potion_candidates:
            if state.gold >= price and state.inv.get(item_id, 0) < 4:
                state.gold -= price
                add_item(state, item_id, 1, items)
                bought = True
                break
        if not bought:
            break


def roll_loot(state: RunState, enemies: List[Enemy], loot_tables, items: Dict[str, Item], rng: random.Random) -> None:
    for e in enemies:
        key = map_loot_key(e.name, e.sprite_type)
        if key not in loot_tables:
            continue
        chance, max_rolls, entries = loot_tables[key]
        if rng.random() > chance or not entries:
            continue
        total = sum(w for _, w, _, _ in entries)
        for _ in range(max(1, max_rolls)):
            pick = rng.uniform(0, total)
            acc = 0.0
            chosen = None
            for row in entries:
                acc += row[1]
                if pick <= acc:
                    chosen = row
                    break
            if not chosen:
                continue
            item_id, _, mn, mx = chosen
            qty = rng.randint(mn, mx)
            add_item(state, item_id, qty, items)


def use_potion_if_needed(state: RunState, items: Dict[str, Item]) -> float:
    mx = max_hp(state, items)
    threshold = 0.40 * mx
    if state.hp > threshold:
        return 0.0
    best_id = ""
    best_heal = 0.0
    for item_id in ("healing_potion", "minor_healing_potion", "forest_taco", "mystery_meat_taco", "campfire_burrito"):
        if state.inv.get(item_id, 0) <= 0:
            continue
        it = items.get(item_id)
        if not it:
            continue
        heal = it.heal_flat + it.heal_pct * mx
        if heal > best_heal:
            best_heal = heal
            best_id = item_id
    if not best_id:
        return 0.0
    state.inv[best_id] -= 1
    if state.inv[best_id] <= 0:
        state.inv.pop(best_id, None)
    before = state.hp
    state.hp = min(mx, state.hp + best_heal)
    return state.hp - before


def simulate_combat(state: RunState, enemies: List[Enemy], items: Dict[str, Item], rng: random.Random) -> bool:
    # Local copies
    local_enemies = [Enemy(**vars(e)) for e in enemies]
    p_hp = state.hp
    p_dmg = player_damage(state, items)
    block_chance, block_dr = player_defense(state, items)
    stamina = 0

    for _turn in range(90):
        alive = [e for e in local_enemies if e.hp > 0]
        if not alive:
            state.hp = p_hp
            return True
        if p_hp <= 0:
            state.hp = 0
            return False

        use_potion_if_needed(state, items)
        p_hp = state.hp

        stamina = min(6, stamina + 1)
        target = max(alive, key=lambda e: e.dmg)
        # choose simple attack profile based on stamina
        if stamina >= 4 and rng.random() < 0.24:
            skill_mult = 1.9
            hits = 1
            stamina -= 4
        elif stamina >= 2 and rng.random() < 0.35:
            skill_mult = 0.78
            hits = 2
            stamina -= 2
        else:
            skill_mult = 1.0
            hits = 1
        total = 0.0
        for _ in range(hits):
            raw = p_dmg * skill_mult * rng.uniform(0.90, 1.10)
            # enemy block
            if rng.random() < target.block_chance:
                raw = max(1.0, raw * (1.0 - target.block_dr))
            target.hp -= raw
            total += raw
        # enemies retaliate
        for e in local_enemies:
            if e.hp <= 0:
                continue
            emult = e.skill_mult if rng.random() < 0.55 else 1.0
            hit = e.dmg * emult * rng.uniform(0.88, 1.12)
            if rng.random() < block_chance:
                hit = max(1.0, hit * (1.0 - block_dr))
            p_hp -= hit
            if p_hp <= 0:
                break
        state.hp = p_hp
    state.hp = max(0.0, state.hp)
    return state.hp > 0


def gain_xp(state: RunState, xp_gain: int) -> None:
    state.xp += xp_gain
    while state.level + 1 < len(XP_TO_LEVEL) and state.xp >= XP_TO_LEVEL[state.level + 1]:
        state.level += 1
        # simple stat spend policy
        if state.level % 2 == 0:
            state.str_stat += 1
        else:
            state.con_stat += 1


def build_non_boss_wave(encounter_idx: int, rng: random.Random) -> List[Enemy]:
    if encounter_idx <= 1:
        pool = [
            Enemy("Bandit Thug", 33, 5, 0.05, 0.25, 1.00, "thug", 4),
            Enemy("Bandit Archer", 24, 5, 0.08, 0.15, 0.85, "archer", 6),
            Enemy("Goblin Scout", 20, 4, 0.03, 0.10, 0.78, "goblin", 3),
            Enemy("Cave Spider", 22, 5, 0.05, 0.10, 0.85, "spider", 3),
        ]
    elif encounter_idx <= 3:
        pool = [
            Enemy("Orc Warrior", 54, 7, 0.10, 0.35, 1.00, "orc", 10),
            Enemy("Dark Mage", 34, 8, 0.04, 0.10, 1.35, "mage", 14),
            Enemy("Troll Brawler", 64, 7, 0.12, 0.40, 1.00, "troll", 8),
            Enemy("Rock Golem", 75, 6, 0.20, 0.55, 1.35, "rock_golem", 12),
            Enemy("Goblin Shaman", 30, 8, 0.04, 0.10, 1.15, "goblin", 11),
        ]
    else:
        pool = [
            Enemy("Death Knight", 78, 10, 0.15, 0.45, 1.20, "death_knight", 20),
            Enemy("Shadow Assassin", 46, 11, 0.08, 0.20, 1.25, "assassin", 18),
            Enemy("Bone Colossus", 94, 8, 0.18, 0.50, 1.25, "colossus", 22),
            Enemy("Orc Warchief", 86, 11, 0.14, 0.40, 1.20, "orc", 21),
        ]
    count = 2 if rng.random() < 0.36 else 1
    rng.shuffle(pool)
    out = [pool[i] for i in range(count)]
    return out


def boss_wave(act: int, dragon_hp: int, dragon_dmg: int) -> List[Enemy]:
    if act == 1:
        return [
            Enemy("Bandit Captain", 58, 2, 0.06, 0.18, 1.00, "bandit_captain", 14),
            Enemy("Bandit Brute", 58, 4, 0.07, 0.22, 1.00, "bandit_brute", 13),
            Enemy("Bandit Lancer", 44, 4, 0.04, 0.12, 0.75, "bandit_lancer", 11),
        ]
    if act == 2:
        return [Enemy("Haunted Sovereign", 92, 6, 0.07, 0.18, 0.95, "haunted_boss_ref", 22)]
    return [Enemy("Ancient Ashen Dragon", dragon_hp, dragon_dmg, 0.18, 0.45, 1.20, "dragon", 90)]


def run_once(items, loot_tables, recipes, dragon_hp: int, dragon_dmg: int, seed: int) -> Tuple[bool, Dict[str, float]]:
    rng = random.Random(seed)
    st = RunState()
    # start items
    add_item(st, "minor_healing_potion", 2, items)
    crafted_count = 0
    shops_visited = 0

    for encounter in range(9):
        # event/shop chance pre-combat (route leg)
        act = 1 + encounter // 3
        if rng.random() < (0.33 if act < 3 else 0.25):
            do_shop(st, act, items, rng)
            shops_visited += 1

        enemies = build_non_boss_wave(encounter, rng) if encounter not in (2, 5, 8) else boss_wave(act, dragon_hp, dragon_dmg)
        won = simulate_combat(st, enemies, items, rng)
        if not won:
            return False, {
                "shops": shops_visited,
                "crafted": crafted_count,
                "gold": st.gold,
                "hp": st.hp,
            }

        # combat rewards
        for e in enemies:
            st.gold += e.gold
            gain_xp(st, max(6, int(e.hp * 0.25)))
        roll_loot(st, enemies, loot_tables, items, rng)
        maybe_equip_upgrades(st, items)

        # camp segment (except after final boss)
        if encounter < 8:
            mx = max_hp(st, items)
            st.hp = min(mx, st.hp + mx * 0.15)  # auto camp heal
            st.hp = min(mx, st.hp + mx * 0.15)  # rest action
            before = sum(st.mats.values())
            craft_best(st, items, recipes)
            after = sum(st.mats.values())
            if after < before:
                crafted_count += 1

    return True, {
        "shops": shops_visited,
        "crafted": crafted_count,
        "gold": st.gold,
        "hp": st.hp,
    }


def run_many(n: int = 2000, seed: int = 42) -> None:
    items = load_items()
    loot_tables = load_loot_tables()
    recipes = load_recipes()
    dragon_hp, dragon_dmg = parse_dragon_stats()

    wins = 0
    shops = 0.0
    crafted = 0.0
    end_hp = 0.0
    for i in range(n):
        ok, m = run_once(items, loot_tables, recipes, dragon_hp, dragon_dmg, seed + i * 17)
        wins += 1 if ok else 0
        shops += m["shops"]
        crafted += m["crafted"]
        end_hp += m["hp"] if ok else 0.0

    wr = wins / n
    avg_shops = shops / n
    avg_crafted = crafted / n
    avg_hp = (end_hp / wins) if wins else 0.0
    print(f"Dragon stats parsed: hp={dragon_hp}, dmg={dragon_dmg}")
    print(f"Runs: {n}")
    print(f"Win rate: {wr*100:.1f}%")
    print(f"Avg shops visited/run: {avg_shops:.2f}")
    print(f"Avg camp craft actions/run: {avg_crafted:.2f}")
    print(f"Avg HP on win: {avg_hp:.1f}")


if __name__ == "__main__":
    run_many()
