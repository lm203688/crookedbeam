extends RefCounted
## Pure rules for Compile Errors: The Crooked Beam.
## A room is an n x n grid. Walls block light. Mirrors ('/' or '\') reflect a beam
## one quarter turn. A beam starts at its border emitter and walks cell by cell.
## A plate is aligned when every lamp cell has been entered by a beam.

const DR := [-1, 0, 1, 0]
const DC := [0, 1, 0, -1]
const RATING_CLEAN := "CLEAN BEAM"
const RATING_STEADY := "STEADY BEAM"
const RATING_LATE := "LATE BEAM"


static func reflect_dir(d: int, ch: String) -> int:
	if ch == "/":
		return d ^ 1
	return 3 - d


static func toggle_char(ch: String) -> String:
	if ch == "/":
		return "\\"
	return "/"


static func initial_mirrors(level: Dictionary) -> Array:
	var out: Array = []
	var s := str(level.get("start", ""))
	for i in range(s.length()):
		out.append(s.substr(i, 1))
	return out


static func solution_mirrors(level: Dictionary) -> Array:
	var out: Array = []
	var s := str(level.get("solution", ""))
	for i in range(s.length()):
		out.append(s.substr(i, 1))
	return out


static func mirror_index_at(level: Dictionary, cell_idx: int) -> int:
	var n: int = int(level.get("size", 5))
	var r: int = cell_idx / n
	var c: int = cell_idx % n
	var mirrors: Array = level.get("mirrors", [])
	for i in range(mirrors.size()):
		var p: Array = mirrors[i]
		if int(p[0]) == r and int(p[1]) == c:
			return i
	return -1


static func trace(level: Dictionary, chars: Array) -> Dictionary:
	var n: int = int(level.get("size", 5))
	var walls := {}
	for p in level.get("walls", []):
		walls[int(p[0]) * n + int(p[1])] = true
	var mirror_at := {}
	var mirrors: Array = level.get("mirrors", [])
	for i in range(mirrors.size()):
		var p: Array = mirrors[i]
		mirror_at[int(p[0]) * n + int(p[1])] = i
	var lit := {}
	var paths: Array = []
	for s in level.get("sources", []):
		var sr: int = int(s[0])
		var sc: int = int(s[1])
		var d: int = int(s[2])
		var r: int = sr
		var c: int = sc
		var cells: Array = []
		cells.append([sr, sc])
		var seen := {}
		while true:
			r += int(DR[d])
			c += int(DC[d])
			if r < 0 or r >= n or c < 0 or c >= n:
				break
			var idx: int = r * n + c
			if walls.has(idx):
				break
			var key: int = idx * 4 + d
			if seen.has(key):
				break
			seen[key] = true
			if mirror_at.has(idx):
				var mi: int = int(mirror_at[idx])
				if mi < chars.size():
					d = reflect_dir(d, str(chars[mi]))
			lit[idx] = true
			cells.append([r, c])
		paths.append({"cells": cells, "dir": d})
	var lamps: Array = level.get("lamps", [])
	var lamp_lit: Array = []
	var count := 0
	for lp in lamps:
		var idx2: int = int(lp[0]) * n + int(lp[1])
		var on: bool = lit.has(idx2)
		lamp_lit.append(on)
		if on:
			count += 1
	return {
		"paths": paths,
		"lit": lit,
		"lit_count": count,
		"lamp_count": lamps.size(),
		"lamp_lit": lamp_lit,
		"solved": lamps.size() > 0 and count == lamps.size(),
	}


static func is_solved(level: Dictionary, chars: Array) -> bool:
	return bool(trace(level, chars)["solved"])


static func rating_for(turns: int, par: int) -> String:
	if turns <= par:
		return RATING_CLEAN
	if turns <= par + 2:
		return RATING_STEADY
	return RATING_LATE


static func rating_rank(r: String) -> int:
	if r == RATING_CLEAN:
		return 3
	if r == RATING_STEADY:
		return 2
	if r == RATING_LATE:
		return 1
	return 0


static func first_unsolved(levels: Array, solved: Dictionary) -> int:
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		if not bool(solved.get(str(int(lv.get("id", i))), false)):
			return i
	return 0


static func first_unsolved_in_chapter(levels: Array, solved: Dictionary, chapter: int) -> int:
	var first_in_ch := -1
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		if int(lv.get("chapter", -1)) != chapter:
			continue
		if first_in_ch < 0:
			first_in_ch = i
		if not bool(solved.get(str(int(lv.get("id", i))), false)):
			return i
	return first_in_ch if first_in_ch >= 0 else 0


static func count_solved(levels: Array, solved: Dictionary) -> int:
	var n := 0
	for lv in levels:
		if bool(solved.get(str(int((lv as Dictionary).get("id", -1))), false)):
			n += 1
	return n


static func level_by_id(levels: Array, id: int) -> int:
	for i in range(levels.size()):
		if int((levels[i] as Dictionary).get("id", -1)) == id:
			return i
	return -1