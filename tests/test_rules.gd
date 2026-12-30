extends SceneTree
## Rules, content and invariant tests for Compile Errors: The Crooked Beam.
## Run: godot --headless --path . --script tests/test_rules.gd

const E = preload("res://scripts/engine.gd")
const DATA_PATH := "res://data/levels.json"

var checks := 0
var fails := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		if fails <= 40:
			printerr("FAIL ", label)


func _finish() -> void:
	if fails == 0:
		print("RULES PASS %d checks, 0 fails" % checks)
		quit(0)
	else:
		printerr("RULES FAIL %d checks, %d fails" % [checks, fails])
		quit(1)


func _mask_of(chars: Array) -> int:
	var mask := 0
	for i in range(chars.size()):
		if str(chars[i]) == "/":
			mask |= (1 << i)
	return mask


func _count_solutions(lv: Dictionary) -> Dictionary:
	var m: int = (lv.get("mirrors", []) as Array).size()
	var found: Array = []
	for mask in range(1 << m):
		var chars: Array = []
		for i in range(m):
			chars.append("/" if (mask & (1 << i)) != 0 else "\\")
		if bool(E.trace(lv, chars)["solved"]):
			found.append(mask)
			if found.size() > 1:
				break
	return {"count": found.size(), "first": int(found[0]) if found.size() > 0 else -1}


func _check_level(lv: Dictionary, label: String) -> void:
	var n: int = int(lv.get("size", 0))
	var mirrors: Array = lv.get("mirrors", [])
	var m: int = mirrors.size()
	var start := str(lv.get("start", ""))
	var sol := str(lv.get("solution", ""))
	var par: int = int(lv.get("par", -1))
	var budget: int = int(lv.get("budget", -1))
	check(n >= 5 and n <= 8, label + " size")
	check(m >= 4 and m <= 10, label + " mirror count")
	check(start.length() == m and sol.length() == m, label + " face strings")
	check(par >= 1 and par <= m, label + " par range")
	check(budget == par + 4, label + " budget par+4")
	check((lv.get("lamps", []) as Array).size() >= 2, label + " lamps")
	check((lv.get("sources", []) as Array).size() == 1, label + " one source")
	var hamming := 0
	for i in range(m):
		if start.substr(i, 1) != sol.substr(i, 1):
			hamming += 1
	check(hamming == par, label + " par equals opening distance")
	var init_chars: Array = E.initial_mirrors(lv)
	check(init_chars.size() == m, label + " initial chars size")
	var tr0: Dictionary = E.trace(lv, init_chars)
	check(not bool(tr0["solved"]), label + " opening plate is unsolved")
	check(int(tr0["lamp_count"]) == (lv.get("lamps", []) as Array).size(), label + " lamp count")
	var sol_chars: Array = E.solution_mirrors(lv)
	var tr1: Dictionary = E.trace(lv, sol_chars)
	check(bool(tr1["solved"]), label + " solution lights every lamp")
	check(int(tr1["lit_count"]) == int(tr1["lamp_count"]), label + " lit count equals lamp count")
	var brute: Dictionary = _count_solutions(lv)
	check(int(brute["count"]) == 1, label + " unique solution by enumeration")
	check(int(brute["first"]) == _mask_of(sol_chars), label + " unique solution matches stored")
	# Toggle every differing mirror once and confirm the plate closes on the last turn.
	var chars: Array = init_chars.duplicate()
	var turns := 0
	for i in range(m):
		if str(chars[i]) != sol.substr(i, 1):
			chars[i] = E.toggle_char(str(chars[i]))
			turns += 1
			if turns < par:
				check(not bool(E.trace(lv, chars)["solved"]), label + " closes early at turn " + str(turns))
	check(turns == par and bool(E.trace(lv, chars)["solved"]), label + " par turns solve")
	check(E.rating_for(par, par) == E.RATING_CLEAN, label + " rating clean")
	check(E.rating_for(par + 1, par) == E.RATING_STEADY, label + " rating steady")
	check(E.rating_for(par + 2, par) == E.RATING_STEADY, label + " rating steady +2")
	check(E.rating_for(par + 3, par) == E.RATING_LATE, label + " rating late")
	check(E.rating_for(par + 4, par) == E.RATING_LATE, label + " rating late budget")


func _initialize() -> void:
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if f == null:
		check(false, "levels.json exists")
		_finish()
		return
	var data = JSON.parse_string(f.get_as_text())
	check(typeof(data) == TYPE_DICTIONARY, "data is dictionary")
	if typeof(data) != TYPE_DICTIONARY:
		_finish()
		return
	# Reflection map and toggle identity.
	check(E.reflect_dir(0, "/") == 1 and E.reflect_dir(1, "/") == 0 and E.reflect_dir(2, "/") == 3 and E.reflect_dir(3, "/") == 2, "slash reflection")
	check(E.reflect_dir(0, "\\") == 3 and E.reflect_dir(3, "\\") == 0 and E.reflect_dir(1, "\\") == 2 and E.reflect_dir(2, "\\") == 1, "backslash reflection")
	check(E.toggle_char("/") == "\\" and E.toggle_char("\\") == "/", "toggle pair")
	check(E.toggle_char(E.toggle_char("/")) == "/", "toggle involution")
	# Hand-built 3x3 room: source (1,0) E, mirror (1,2), lamp (0,2).
	var toy := {"size": 3, "walls": [[0, 0]], "mirrors": [[1, 2]], "sources": [[1, 0, 1]], "lamps": [[0, 2], [1, 1]]}
	check(bool(E.trace(toy, ["/"])["solved"]), "toy slash reflects east to north and lights both lamps")
	check(not bool(E.trace(toy, ["\\"])["solved"]), "toy backslash reflects east to south and misses top lamp")
	check(int(E.trace(toy, ["\\"])["lit_count"]) == 1, "toy backslash lights only the inline lamp")
	# Wall blocks the inline beam and lamps stay dark.
	var toy_wall := {"size": 3, "walls": [[1, 1]], "mirrors": [[1, 2]], "sources": [[1, 0, 1]], "lamps": [[0, 2], [1, 1]]}
	check(int(E.trace(toy_wall, ["/"])["lit_count"]) == 0, "toy wall blocks all light")
	check(E.mirror_index_at(toy, 5) == 0 and E.mirror_index_at(toy, 4) == -1, "mirror lookup")
	# Manually built second toy: direct beam with no mirror.
	var direct := {"size": 4, "walls": [], "mirrors": [], "sources": [[2, 0, 1]], "lamps": [[2, 3]]}
	check(bool(E.trace(direct, [])["solved"]), "direct beam lights far lamp")
	direct["walls"] = [[2, 2]]
	check(not bool(E.trace(direct, [])["solved"]), "wall blocks direct beam")
	# Data shape.
	var levels: Array = data.get("levels", [])
	var daily: Array = data.get("daily", [])
	var lenses: Array = data.get("lenses", [])
	var chapters: Array = data.get("chapters", [])
	check(levels.size() == 90, "90 campaign rooms")
	check(daily.size() == 365, "365 daily rooms")
	check(lenses.size() == 8, "8 optics")
	check(chapters.size() == 6, "6 galleries")
	var lens_ids := {}
	for l in lenses:
		lens_ids[str((l as Dictionary).get("id", ""))] = true
	for ch in range(6):
		var cnt := 0
		for lv in levels:
			if int((lv as Dictionary).get("chapter", -1)) == ch:
				cnt += 1
		check(cnt == 15, "gallery %d has 15 rooms" % ch)
	var keys := {}
	for i in range(levels.size()):
		_check_level(levels[i], "L%d" % i)
		check(int(levels[i].get("id", -1)) == i, "L%d id sequential" % i)
		check(lens_ids.has(str(levels[i].get("lens", ""))), "L%d lens exists" % i)
	for lv in daily:
		var key := str((lv as Dictionary).get("key", ""))
		check(not keys.has(key), "daily key unique " + key)
		keys[key] = true
		_check_level(lv, "D" + key)
		check(lens_ids.has(str((lv as Dictionary).get("lens", ""))), "D" + key + " lens exists")
	check(keys.size() == 365, "daily key total")
	# Helpers.
	var solved_map := {"0": true, "1": true, "15": true}
	check(E.count_solved(levels, solved_map) == 3, "count solved")
	check(E.first_unsolved(levels, solved_map) == 2, "first unsolved")
	check(E.first_unsolved_in_chapter(levels, solved_map, 1) == 16, "first unsolved in gallery II")
	check(E.level_by_id(levels, 44) == 44 and E.level_by_id(levels, 999) == -1, "level_by_id")
	check(E.rating_rank(E.RATING_CLEAN) > E.rating_rank(E.RATING_STEADY), "rank clean > steady")
	check(E.rating_rank(E.RATING_STEADY) > E.rating_rank(E.RATING_LATE), "rank steady > late")
	check(E.rating_rank("") == 0, "rank empty")
	_finish()