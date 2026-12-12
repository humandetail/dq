"""Build versioned map objects from SLK, profiles and binary object overrides."""

import hashlib
import json
from pathlib import Path
import re
import runpy
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "reference/map-17.2.6"
OUTPUT = ROOT / "src/game/v17"
INVOKED_SPELLS = {f"A{number}" for number in range(292, 302)}
parse_slk = runpy.run_path(str(ROOT / "tools/build_map_reference.py"))["parse_slk"]


def read_json(path):
    return json.loads(path.read_text())


def profiles():
    result = {}
    for path in sorted((SOURCE / "files/units").glob("*.txt")):
        section = None
        for line in path.read_text(encoding="utf-8-sig").splitlines():
            line = line.strip()
            if line.startswith("[") and line.endswith("]"):
                section = line[1:-1]
                result.setdefault(section, {})
            elif section and "=" in line and not line.startswith("//"):
                key, value = line.split("=", 1)
                result[section][key] = value
    return result


def clean_name(value):
    return re.sub(r"\|c[0-9a-fA-F]{8}|\|r", "", value).strip('"')


def main():
    tables = {}
    for path in sorted((SOURCE / "files/units").glob("*.slk")):
        rows = parse_slk(path)
        primary_key = next(iter(rows[0]))
        tables[path.stem.lower()] = {row[primary_key]: row for row in rows}
    profile = profiles()
    unknown = []
    groups = {
        "units": ("w3u", "unitmetadata", ["unitdata", "unitbalance", "unitui", "unitweapons", "unitabilities"]),
        "items": ("w3t", "unitmetadata", ["itemdata"]),
        "abilities": ("w3a", "abilitymetadata", ["abilitydata"]),
    }
    result = {}
    for group, (extension, metadata_file, source_tables) in groups.items():
        objects = {}
        for table in source_tables:
            for identity, fields in tables[table].items():
                objects.setdefault(identity, {}).update(fields)
        for identity in objects:
            objects[identity]["profile"] = dict(profile.get(identity, {}))
        metadata = {row["ID"]: row for row in parse_slk(
            ROOT / "reference/warcraft-client/files/units" / (metadata_file + ".slk"))}
        for record in read_json(SOURCE / "audit" / ("war3map." + extension + ".json")):
            identity = record["new"].strip("\0") or record["old"]
            if identity not in objects:
                objects[identity] = dict(objects.get(record["old"], {}))
                objects[identity]["profile"] = dict(profile.get(identity, {}))
            target = objects[identity]
            for modification in record["mods"]:
                field = metadata.get(modification["key"])
                if field is None:
                    unknown.append({"group": group, "id": identity, **modification})
                    continue
                name = field["field"]
                # Warcraft's metadata names Data; the binary data index selects A, B, ... .
                if field.get("data", 0) > 0:
                    name += chr(ord("A") + modification["data"] - 1)
                if field.get("repeat", 0) > 0:
                    name += str(modification["level"])
                destination = target["profile"] if field["slk"] == "Profile" else target
                destination[name] = modification["value"]
        result[group] = objects

    cards = []
    pools = {"N": (701, 717), "R": (651, 659), "SR": (551, 619), "SSR": (501, 515)}
    for rarity, (first, last) in pools.items():
        for number in range(first, last + 1):
            identity = f"i{number}"
            item = result["items"][identity]
            ability = result["abilities"][item["abilList"]]
            target = ability["UnitID1"].split(",")[0]
            assert target in result["units"], (identity, target)
            cards.append({"id": identity, "rarity": rarity, "unitId": target,
                          "name": clean_name(item["profile"]["Name"])})
    result["cards"] = cards
    result["version"] = "17.2.6"
    result["sourceSha256"] = read_json(SOURCE / "index.json")["sources"][0]["sha256"]
    OUTPUT.mkdir(parents=True, exist_ok=True)
    util_script = (SOURCE / "files/scripts/utils/util.lua").read_text()
    temp_block = re.search(r"local temp_arr = \{(.*?)\n\}", util_script, re.S)[1]
    temporary_units = re.findall(r"\[GetId\('([^']+)'\)\]\s*=\s*1", temp_block)
    (OUTPUT / "temporary-units.json").write_text(json.dumps(temporary_units, indent=2) + "\n")
    unit_names = {identity: clean_name(str(unit["profile"].get("Name", identity))).split("|n")[0]
                  for identity, unit in result["units"].items()}
    (OUTPUT / "unit-names.json").write_text(json.dumps(unit_names, ensure_ascii=False, indent=2) + "\n")
    model_script = (SOURCE / "files/scripts/model/model_change.lua").read_text()
    model_script = re.sub(r"--\[\[.*?\]\]", "", model_script, flags=re.S)
    model_script = re.sub(r"--[^\n]*", "", model_script)
    model_block = re.search(r"local Model_Skill_Arr = \{(.*?)\n\}", model_script, re.S)[1]
    model_names = {identity: name for name, identity in re.findall(r'\{"([^"]+)",\s*"(S\d{3})"\}', model_script)}
    swap_blocks = list(re.finditer(r"(?:if|elseif)\(SkillId == GetId\('(S\d{3})'\)\) then", model_script))
    model_swaps = {}
    for index, block in enumerate(swap_blocks):
        body = model_script[block.end():swap_blocks[index + 1].start() if index + 1 < len(swap_blocks) else len(model_script)]
        for helper in re.findall(r"UnitAddAbility\(\s*unit,\s*GetId\('([^']+)'\)\)", body):
            ability = result["abilities"].get(helper, {})
            if ability.get("code") != "ANeg":
                continue
            for field, value in ability.items():
                if re.fullmatch(r"Data[A-I]1", field) and isinstance(value, str) and "," in value:
                    replacement, original = value.split(",")
                    model_swaps.setdefault(block[1], {})[original] = replacement
    hero_skins = []
    for choice, unlock, effect, kind in re.findall(r'\{GetId\("(S\d{3})"\),\s*"(k\d{3})",\s*"(R\d{3})",\s*(\d+)\}', model_block):
        target = result["abilities"][effect].get("UnitID1", "")
        if not target.startswith("G"):
            continue
        identity = result["units"][target]["profile"].get("Ubertip", "")
        assert identity.isdigit(), (choice, target, identity)
        original = f"H{int(identity):03}"
        assert original in result["units"], (choice, original)
        skills = {before: after for before, after in zip(result["units"][original]["heroAbilList"].split(","),
                                                        result["units"][target]["heroAbilList"].split(",")) if before != after}
        skills.update(model_swaps.get(choice, {}))
        hero_skins.append({"choice": choice, "unlock": unlock, "from": original, "to": target,
                           "name": model_names.get(choice, clean_name(result["abilities"][effect]["profile"]["Name"])), "skills": skills})
    (OUTPUT / "hero-skins.json").write_text(json.dumps(hero_skins, ensure_ascii=False, indent=2) + "\n")
    circle_block = re.search(r"local boxskinID = \{([^}]+)\}", model_script)[1]
    circle_skins = set(re.findall(r"GetId\('(S\d{3})'\)", circle_block))
    appearances = []
    for choice, unlock, effect, kind in re.findall(r'\{GetId\("(S\d{3})"\),\s*"(k\d{3})",\s*"(R\d{3})",\s*(\d+)\}', model_block):
        ability = result["abilities"][effect]
        unit = ability.get("UnitID1", "")
        if unit.startswith("G"):
            continue
        slot = ("circle" if choice in circle_skins else "worker") if kind == "1" else {"2":"aura", "3":"wings", "4":"title", "5":"accent"}[kind]
        entry = {"id":choice, "name":clean_name(result["abilities"][choice]["profile"]["Name"]),
                 "effectId":effect, "unlockTech":unlock, "slot":slot, "models":[]}
        if kind == "1":
            assert unit in result["units"], (choice, unit)
            entry["unitId"] = unit
        else:
            art = ability["profile"]["TargetArt"]
            assert "," not in art and art.lower().endswith((".mdl", ".mdx")), (choice, art)
            attachment = ability["profile"].get("Targetattach", "origin")
            assert attachment in ["origin", "chest", "overhead"], (choice, attachment)
            entry["models"].append({"id":choice, "original":art, "attachment":attachment})
        appearances.append(entry)
    (OUTPUT / "appearances.json").write_text(json.dumps(appearances, ensure_ascii=False, indent=2) + "\n")
    skill_descriptions = {}
    hotkeys = {}
    for identity, ability in result["abilities"].items():
        ability_profile = ability["profile"]
        description = clean_name(str(ability_profile.get("Ubertip", "") if identity in INVOKED_SPELLS else
                                     ability_profile.get("Researchubertip", ability_profile.get("Ubertip", "")))).replace("|n", "\n").strip()
        if identity == "A262":
            description = clean_name(ability_profile["Ubertip"]).replace("|n", "\n")
        parts = re.split(r"等级\s*(\d+)\s*", description)
        skill_descriptions[identity] = {"effect": parts[0].strip(),
                                        "ranks": {parts[index]: parts[index + 1].strip() for index in range(1, len(parts), 2)}}
        keys = {kind: str(ability_profile[field]).lower() for kind, field in [("cast", "Hotkey"), ("learn", "Researchhotkey")]
                if field in ability_profile and re.fullmatch(r"[a-zA-Z0-9]", str(ability_profile[field]))}
        if keys:
            hotkeys[identity] = keys
    (OUTPUT / "skill-descriptions.json").write_text(json.dumps(skill_descriptions, ensure_ascii=False, indent=2) + "\n")
    (OUTPUT / "hotkeys.json").write_text(json.dumps(hotkeys, ensure_ascii=False, indent=2) + "\n")
    buff_labels = {identity: {field: clean_name(str(fields[field])).replace("|n", "\n")
                              for field in ["Bufftip", "Buffubertip"] if field in fields}
                   for identity, fields in profile.items() if "Bufftip" in fields}
    (OUTPUT / "buff-labels.json").write_text(json.dumps(buff_labels, ensure_ascii=False, indent=2) + "\n")
    weapon_changes = {}
    for change in read_json(SOURCE / "audit/slk-diff.json"):
        if change["table"] == "unitweapons" and change["status"] == "changed":
            weapon_changes[change["id"]] = [entry["field"] for entry in change["changes"]]
    (OUTPUT / "weapon-changes.json").write_text(json.dumps(weapon_changes, separators=(",", ":")) + "\n")
    challenge_script = (SOURCE / "files/scripts/model/challengeshop.lua").read_text()
    challenge_script = re.sub(r"--\[\[.*?\]\]", "", challenge_script, flags=re.S)
    challenge_script = re.sub(r"--[^\n]*", "", challenge_script)
    boss_block = re.search(r"local BOSS_List\s*=\s*\{(.*?)\n\}", challenge_script, re.S)[1]
    boss_rows = re.findall(r'\{"([^"\n]+)",\s*"(m\d{2})",\s*(\d+),\s*([\d.]+)\}', boss_block)
    reward_rows = re.findall(r"(?:if|elseif)\s*\(GetId\(['\"](m\d{3})['\"]\)\s*==\s*unitID\)\s*then\s*itemID\s*=\s*['\"](i\d{3})['\"]", challenge_script)
    rewards = dict(reward_rows)
    assert len(boss_rows) == len(rewards) == 10
    families = []
    for name, prefix, count, interval in boss_rows:
        unit_ids = [prefix + str(stage) for stage in [1, 2, 3]]
        assert all(identity in result["units"] for identity in unit_ids)
        families.append({"name": name, "unitIds": unit_ids, "count": int(count),
                         "interval": max(.1, float(interval)), "rewardItem": rewards[unit_ids[2]]})
    (OUTPUT / "challenges.json").write_text(json.dumps(families, ensure_ascii=False, indent=2) + "\n")
    item_script = (SOURCE / "files/scripts/model/item.lua").read_text()
    exchange_block = re.search(r"local Wshop_Item_Data = \{(.*?)\n\}", item_script, re.S)[1]
    exchange_offers = [{"id": identity, "card": identity, "name": name, "acquisition": int(kind)}
                       for identity, name, kind in re.findall(r'\{"(i\d{3})",[^\n]+?,\s*"([^"\n]+)",\s*(\d)\}', exchange_block)]
    assert len(exchange_offers) == 14
    (OUTPUT / "hero-exchanges.json").write_text(json.dumps(exchange_offers, ensure_ascii=False, indent=2) + "\n")
    map_data = (SOURCE / "files/scripts/model/mapdata.lua").read_text()
    fast_timing = {}
    for key in ["Fast_time_of_space", "Fast_time_of_show", "Fast_time_of_show_rate", "Fast_time_of_delay_show"]:
        block = re.search(r"\b" + key + r"\s*=\s*\{([^}]+)\}", map_data)[1]
        fast_timing[key] = [float(value) if "." in value else int(value)
                            for value in re.findall(r"\d+(?:\.\d+)?", block)]
        assert len(fast_timing[key]) == 54
    (OUTPUT / "fast-wave-timing.json").write_text(json.dumps(fast_timing, indent=2) + "\n")
    abyss_block = re.search(r"local Item_Abyss_Open\s*=\s*\{(.*?)\n\}", item_script, re.S)[1]
    abyss_rewards = []
    for weight, block in re.findall(r"\{(\d+),([^}]+)\}", abyss_block):
        abyss_rewards.append({"weight": int(weight), "items": re.findall(r"['\"](i\d{3})['\"]", block)})
    (OUTPUT / "abyss-rewards.json").write_text(json.dumps(abyss_rewards, separators=(",", ":")) + "\n")
    elite_script = (SOURCE / "files/scripts/model/jingrui.lua").read_text()
    elite_rows = re.findall(r'\[(\d+)\]\s*=\s*\{"([^"]+)",\s*(\d+),\s*"([^"]+)"\}', elite_script)
    elite_stats = {}
    for identity, block in re.findall(r"(?:if|elseif)\s+(\d+)\s*==\s*index\s+then(.*?)(?=elseif|\n\s*end)", elite_script, re.S):
        elite_stats[int(identity)] = {key: float(value) for key, value in
            re.findall(r"attiredData\.([\w.]+(?:\[\d+\])?)\s*=\s*attiredData\.[\w.]+(?:\[\d+\])?\s*\+\s*([\d.]+)", block)}
    elite_rewards = [{"id": int(identity), "name": name, "level": int(level), "description": description,
                      "stats": elite_stats[int(identity)]} for identity, name, level, description in elite_rows]
    assert len(elite_rewards) == 54 and all(reward["stats"] for reward in elite_rewards)
    (OUTPUT / "elite-rewards.json").write_text(json.dumps(elite_rewards, ensure_ascii=False, indent=2) + "\n")
    seasons = {}
    for key, suffix in [("spring", ""), ("summer", "_sumber"), ("autumn", "_autumn"),
                        ("winter", "_winter"), ("springWar", "_spring"), ("summerWar", "_sum_war")]:
        script = (SOURCE / f"files/scripts/model/mall_activitytask{suffix}.lua").read_text()
        tasks_block = re.search(r"task_Arr = \{(.*?)\n\s*\}", script, re.S)[1]
        tasks = {}
        for index, row in enumerate(re.findall(r"\{([^{}]+)\}", tasks_block), 1):
            tasks[str(index)] = {str(column): value for column, value in enumerate(json.loads("[" + row + "]"), 1)}
        rewards_block = re.search(r"local Mall_Reward_List(?:_Sum)? = \{(.*?)\n\}", script, re.S)[1]
        rewards = {}
        for index, row in enumerate(re.findall(r"\{([^{}]+)\}", rewards_block), 1):
            rewards[str(index)] = {str(column): value for column, value in enumerate(json.loads("[" + row + "]"), 1)}
        assert len(tasks) == 9 and len(rewards) == 30
        seasons[key] = {"tasks": tasks, "rewards": rewards}
    (OUTPUT / "seasons.json").write_text(json.dumps(seasons, ensure_ascii=False, indent=2) + "\n")
    chest_pools = {}
    for tier in range(1, 5):
        block = re.search(r"local BOX_" + str(tier) + r"_Drop\s*=\s*\{(.*?)\n\}", item_script, re.S)[1]
        chest_pools[f"i{400+tier}"] = [{"weight": int(weight), "entries": re.findall(r"['\"](i\d{3})['\"]", row)}
            for weight, row in re.findall(r"\{(\d+),([^}]+)\}", block)]
    (OUTPUT / "chest-pools.json").write_text(json.dumps(chest_pools, indent=2) + "\n")
    divine_script = (SOURCE / "files/scripts/model/item/i258.lua").read_text()
    divine_script = re.sub(r"--[^\n]*", "", divine_script)
    divine_block = re.search(r"local RandomSkill_List = \{(.*?)\n\}", divine_script, re.S)[1]
    divine_forms = re.findall(r'\{"(P\d{3})"', divine_block)[:-1]
    fixed_block = re.search(r"local Luck_Arr = \{(.*?)\n\}", divine_script, re.S)[1]
    fixed_books = {identity: divine_forms[int(index)-1] for identity, index in
                   re.findall(r'\{"(i\d{3})",\s*(\d+)\}', fixed_block)}
    assert len(divine_forms) == len(fixed_books) == 20
    (OUTPUT / "divine-books.json").write_text(json.dumps({"forms": divine_forms, "fixed": fixed_books}, indent=2) + "\n")
    challenge_choices = (SOURCE / "files/scripts/model/item/i298.lua").read_text()
    challenge_choices = re.search(r"local Shop_FinishItem_Arr = \{(.*?)\n\}", challenge_choices, re.S)[1]
    choice_rewards = {
        "i287": ["i131", "i133", "i262"],
        "i298": re.findall(r"\{GetId\('([^']+)'\)", challenge_choices),
        "i299": ["i132", "i134", "i263"],
    }
    owned_choices = {
        "SR": [identity.replace("x", "i", 1) for unit in result["units"].values()
               if unit["profile"].get("Name") == "英雄自选商店"
               for identity in unit["profile"]["Sellitems"].split(",") if identity != "i400"],
        "divine": list(fixed_books),
        "artifact": result["units"]["w134"]["profile"]["Sellitems"].split(","),
    }
    (OUTPUT / "choice-rewards.json").write_text(json.dumps({"items": choice_rewards, "owned": owned_choices}, indent=2) + "\n")
    roulette_script = (SOURCE / "files/scripts/model/luckdraw.lua").read_text()
    roulette_script = re.sub(r"--[^\n]*", "", roulette_script)
    roulette_pools = []
    for tier in range(1, 6):
        block = re.search(r"local rewardItem_" + str(tier) + r"\s*=\s*\{(.*?)\n\}", roulette_script, re.S)[1]
        roulette_pools.append([{"weight": int(weight), "items": re.findall(r"'(i\d{3})'", row)}
                               for weight, row in re.findall(r"\{(\d+),([^}]+)\}", block)])
    activity_script = (SOURCE / "files/scripts/model/active_main_switch.lua").read_text()
    kill_block = re.search(r"local FShop_Arr = \{(.*?)\n\}", activity_script, re.S)[1]
    kill_prices = {identity: int(price) for identity, price in re.findall(r"\[GetId\('(\w{4})'\)\] = (\d+)", kill_block)}
    forging = dict(re.findall(r"(?:if|elseif) itemID == GetId\('(\w{4})'\) then\s*UnitAddItem\( unit, CreateItem\(GetId\('(\w{4})'\)", activity_script))
    assert len(forging) == 10
    festival_script = (SOURCE / "files/scripts/model/new_year_activities.lua").read_text()
    festival_pools = {}
    for key, table in [("fireworks", "Fireworks_Goods_Catalog"), ("lantern", "XueGaoReward")]:
        block = re.search(r"local " + table + r"\s*=\s*\{(.*?)\n\}", festival_script, re.S)[1]
        festival_pools[key] = [{"weight": int(weight), "items": re.findall(r"'(i\d{3})'", row)}
                               for weight, row in re.findall(r"\{(\d+),([^}]+)\}", block)]
    (OUTPUT / "activities.json").write_text(json.dumps({"roulettePools": roulette_pools, "killPrices": kill_prices, "forging": forging,
                                                       **festival_pools}, indent=2) + "\n")
    recipe_block = re.search(r"local itemComList\s*=\s*\{(.*?)\n\}", item_script, re.S)[1]
    recipes = []
    for line in recipe_block.splitlines():
        identities = re.findall(r"GetId\(['\"](\w{4})['\"]\)", line)
        if identities:
            recipes.append({"result": identities[0], "materials": identities[1:]})
    assert len(recipes) == 96
    previous_items = read_json(ROOT / "docs/m2-item-index.json")["items"] + read_json(ROOT / "src/game/m2/m3-items.json")
    selected_items = {item["id"]: item for item in previous_items}
    for identity in ["i234", "i236", "i237", "i329", "i421", "i422", "i800"]:
        selected_items[identity] = {"id": identity, "kind": "模式道具", "sourceAcquisitionText": "无尽／深渊"}
    selected_items["i724"] = {"id": "i724", "kind": "局内转化道具", "sourceAcquisitionText": "随机奖励"}
    for identity in ["y011", "y012"]:
        selected_items[identity] = {"id": identity, "kind": "节日道具", "sourceAcquisitionText": "历史活动"}
    for pool in roulette_pools:
        for row in pool:
            for identity in row["items"]:
                selected_items.setdefault(identity, {"id": identity, "kind": "局内装备", "sourceAcquisitionText": "开心转盘"})
    for identity in ["i284", "i285", "i286", "i287", "i292", "i297", "i298", "i299", "v099",
                     "i007", "i008", *owned_choices["artifact"], *[f"i{number}" for number in range(350, 357)]]:
        selected_items[identity] = {"id": identity, "kind": "英雄强化", "sourceAcquisitionText": "强化商店／妖刀进化"}
    for pool in chest_pools.values():
        for group in pool:
            for identity in group["entries"]:
                selected_items.setdefault(identity, {"id": identity, "kind": "宝箱道具", "sourceAcquisitionText": "宝箱"})
    for recipe in recipes:
        for identity in [recipe["result"], *recipe["materials"]]:
            selected_items.setdefault(identity, {"id": identity, "kind": "局内装备／组件", "sourceAcquisitionText": "合成"})
    for family in families:
        selected_items.setdefault(family["rewardItem"], {"id": family["rewardItem"], "kind": "局内装备／组件", "sourceAcquisitionText": "挑战商店"})
    recipe_by_id = {recipe["result"]: (index + 1, recipe["materials"]) for index, recipe in enumerate(recipes)}
    locations = {"i333": "神秘商店", "i456": "神秘商店", "i458": "神秘商店", "i460": "神秘商店", "i335": "挑战商店", "i336": "挑战商店"}
    runtime_items = []
    runtime_fields = {}
    for identity, previous in selected_items.items():
        item = result["items"][identity]
        entry = {"id": identity, "kind": previous["kind"], "sourceAcquisitionText": previous["sourceAcquisitionText"],
                     "name": clean_name(item["profile"]["Name"]), "objectGold": item.get("goldcost"), "objectLumber": item.get("lumbercost")}
        entry.pop("materialsInSourceOrder", None)
        entry.pop("recipeIndex", None)
        if identity in recipe_by_id:
            entry["recipeIndex"], entry["materialsInSourceOrder"] = recipe_by_id[identity]
            entry["sourceAcquisitionText"] = "合成"
        if identity in locations:
            entry["sourceAcquisitionText"] = locations[identity]
            entry["kind"] = "制作书"
        runtime_items.append(entry)
        runtime_fields[identity] = {field: item.get(field) for field in ["Level", "goldcost", "lumbercost", "uses", "pawnable", "droppable", "stockMax", "stockRegen"]}
    descriptions = {identity: clean_name(result["items"][identity]["profile"].get("Ubertip", "")).replace("|n", "\n").strip()
                    for identity in selected_items}
    (OUTPUT / "item-descriptions.json").write_text(json.dumps(descriptions, ensure_ascii=False, indent=2) + "\n")
    (OUTPUT / "items.json").write_text(json.dumps(runtime_items, ensure_ascii=False, indent=2) + "\n")
    (OUTPUT / "item-fields.json").write_text(json.dumps(runtime_fields, ensure_ascii=False, indent=2) + "\n")
    inheritance = re.search(r"local Item_Inherit_Charges\s*=\s*\{([^}]+)\}", item_script)[1]
    exclusive_block = re.search(r"local Item_Not_Togerther\s*=\s*\{(.*?)\n\}", item_script, re.S)[1]
    lifecycle = {"inheritance": re.findall(r"GetId\(['\"](\w{4})['\"]\)", inheritance),
                 "exclusions": [re.findall(r"GetId\(['\"](\w{4})['\"]\)", line) for line in exclusive_block.splitlines() if "GetId" in line]}
    stack_block = re.search(r"local Item_Count\s*=\s*\{([^}]+)\}", item_script)[1]
    lifecycle["stackMerge"] = re.findall(r"GetId\(['\"](\w{4})['\"]\)", stack_block)
    (OUTPUT / "item-lifecycle.json").write_text(json.dumps(lifecycle, ensure_ascii=False, indent=2) + "\n")
    spell_parameters = {}
    for identity, ability in result["abilities"].items():
        levels = ability.get("levels", 1)
        description = clean_name(ability["profile"].get("Researchubertip", ""))
        if identity in INVOKED_SPELLS:
            # Invoked spells are not learned; A292 retains a generic Blizzard
            # research tooltip. Their dedicated current tooltip defines cooldowns.
            description = clean_name(ability["profile"]["Ubertip"])
        parameters = {}
        for name, field, pattern in [
            ("mana", "Cost", r"耗蓝[：:]?\s*(\d+(?:\.\d+)?)"),
            ("cooldown", "Cool", r"冷却(?:时间)?[：:]?\s*(\d+(?:\.\d+)?)秒"),
        ]:
            described = [float(value) for value in re.findall(pattern, description)]
            if len(described) == levels:
                values = described
            elif len(described) == 1:
                values = described * levels
            else:
                values = [ability.get(field + str(level)) for level in range(1, levels + 1)]
            if all(isinstance(value, (int, float)) for value in values):
                parameters[name] = values
        if identity == "A351":
            # Dedicated current stance tooltip says2s; generic research says5s.
            parameters["cooldown"] = [2] * levels
        if identity == "A288":
            # Dedicated tooltip says4s (ASCII s), unlike the object Cool1=4.3.
            parameters["cooldown"] = [4]
        if parameters:
            spell_parameters[identity] = parameters
    (OUTPUT / "spell-parameters.json").write_text(
        json.dumps(spell_parameters, ensure_ascii=False, separators=(",", ":")) + "\n")
    destination = OUTPUT / "objects.json"
    destination.write_text(json.dumps(result, ensure_ascii=False, separators=(",", ":")) + "\n")
    (SOURCE / "audit/unmapped-runtime-overrides.json").write_text(
        json.dumps(unknown, ensure_ascii=False, indent=2) + "\n")
    # Regression probes cover overwritten identities and native levels 5/6.
    assert len(cards) == 110
    assert next(card for card in cards if card["id"] == "i615")["unitId"] == "H001"
    assert next(card for card in cards if card["id"] == "i501")["unitId"] == "H084"
    assert result["abilities"]["W012"]["Cool5"] == 45
    assert result["abilities"]["A019"]["Cost6"] == 200
    assert result["items"]["i332"]["profile"]["Name"].find("永恒之物") >= 0
    print(json.dumps({"cards": len(cards), "units": len(result["units"]),
                      "abilities": len(result["abilities"]), "items": len(result["items"]),
                      "unmappedOverrides": len(unknown),
                      "sha256": hashlib.sha256(destination.read_bytes()).hexdigest()}))


if __name__ == "__main__":
    main()
