extends SceneTree
## Headless full-flow UI smoke test for Compile Errors: The Crooked Beam.
## Run: godot --headless --path . --quit-after 4000 --script tests/smoke_ui.gd

const E = preload("res://scripts/engine.gd")

var main: Control
var fails := 0
var checks := 0


func _ck(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _initialize() -> void:
	_run.call_deferred()


func _reset(sound: bool = false) -> void:
	main.progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {},
		"settings": {"sound": sound}, "current": 0}
	main._normalize_progress()


func _center_of(idx: int) -> Vector2:
	for h in main.cell_hits:
		if int(h["idx"]) == idx:
			return (h["rect"] as Rect2).get_center()
	return Vector2(-1, -1)


func _tap_cell(idx: int) -> void:
	var c := _center_of(idx)
	_ck(c.x >= 0.0, "cell %d has hit rect" % idx)
	main._pointer_down(c)


func _mirror_cell(lv: Dictionary, mi: int) -> int:
	var n: int = int(lv.get("size", 5))
	var p: Array = (lv.get("mirrors", []) as Array)[mi]
	return int(p[0]) * n + int(p[1])


func _solve_by_pointer(with_frames: bool = false) -> void:
	var lv: Dictionary = main.level
	var sol := str(lv.get("solution", ""))
	for mi in range(sol.length()):
		if str(main.mirror_chars[mi]) != sol.substr(mi, 1):
			_tap_cell(_mirror_cell(lv, mi))
			if with_frames:
				await _frames(1)


func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	main = scene.instantiate()
	get_root().add_child(main)
	await _frames(3)

	main.today_override = "2026-12-30"
	_reset(false)
	_ck(main.screen == "title", "boot to title")
	_ck(main.font_display != null and main.font_bold != null and main.font_body != null and main.font_mono != null, "fonts loaded")
	_ck(main.levels.size() == 90 and main.daily.size() == 365 and main.daily_by_key.size() == 365, "data loaded")
	_ck(main.lenses.size() == 8 and main.chapters.size() == 6 and main.lens_by_id.size() == 8, "codex and chapters loaded")
	_ck(main.buttons.has("begin") and main.buttons.has("daily") and main.buttons.has("codex") and main.buttons.has("manual") and main.buttons.has("settings"), "title buttons registered")

	# Title -> manual -> back.
	main._pointer_down((main.buttons["manual"] as Rect2).get_center())
	await _frames(2)
	_ck(main.screen == "manual" and main.buttons.has("manual_back") and main.buttons.has("manual_start"), "manual opens with back and start")
	main._on_button("manual_back")
	await _frames(1)
	_ck(main.screen == "title", "manual back returns title")

	# Begin starts room 1 fresh.
	main._on_button("begin")
	await _frames(3)
	_ck(main.screen == "game" and not main.is_daily and main.level_index == 0, "begin starts room 1")
	_ck(not main.solved and not main.failed and main.turns_used == 0 and main.history.is_empty(), "initial room fresh")
	_ck(main.mirror_chars.size() == (main.level.get("mirrors", []) as Array).size(), "mirror faces initialized")
	_ck(main.cell_hits.size() == 25, "5x5 room exposes 25 cell hit zones")
	_ck(main.buttons.has("undo") and main.buttons.has("restart") and main.buttons.has("to_ledger"), "game controls registered")

	# Empty/lamp/source/wall taps do not consume a turn; mirror taps do.
	var lv0: Dictionary = main.level
	var n0: int = int(lv0.get("size", 5))
	var non_mirror := -1
	for i in range(n0 * n0):
		if E.mirror_index_at(lv0, i) < 0:
			non_mirror = i
			break
	_tap_cell(non_mirror)
	_ck(main.turns_used == 0 and main.message == "ONLY A BRASS MIRROR CAN TURN.", "non-mirror tap is a no-op")

	# Solve room 1 through real pointer hit zones.
	var par0: int = int(lv0.get("par", 1))
	await _solve_by_pointer(true)
	_ck(main.solved, "room 1 solved via pointer cells")
	_ck(main.turns_used == par0, "room 1 uses par turns")
	_ck(main.run_rating == E.RATING_CLEAN and main.stored_rating == E.RATING_CLEAN, "clean beam rating recorded")
	_ck(bool(main.progress["solved"].get("0", false)), "room 1 saved solved")
	_ck(str(main.progress["ratings"].get("0", "")) == E.RATING_CLEAN, "room 1 rating saved")
	_ck(bool(main.progress["seen"].get("quarter", false)), "room 1 unlocks quarter optic")
	_ck(main.buttons.has("next") and main.buttons.has("replay") and main.buttons.has("pass_done"), "solved overlay controls registered")
	var saved = JSON.parse_string(FileAccess.get_file_as_string(main.SAVE_PATH))
	_ck(typeof(saved) == TYPE_DICTIONARY and saved["solved"].has("0"), "save file contains room 1")
	# Input locks after solve.
	var locked_turns: int = main.turns_used
	var locked_chars: String = "".join(PackedStringArray(main.mirror_chars))
	main._tap_at(_mirror_cell(main.level, 0))
	main._on_button("undo")
	_ck("".join(PackedStringArray(main.mirror_chars)) == locked_chars and main.turns_used == locked_turns, "solved room ignores taps and undo")
	main._on_button("next")
	await _frames(3)
	_ck(main.level_index == 1 and not main.solved and main.turns_used == 0, "next advances to room 2")

	# Reopen solved room 1 shows solved view and rating.
	main._start_level(0)
	await _frames(2)
	_ck(main.solved and main.stored_rating == E.RATING_CLEAN and main.turns_used == par0, "reopened solved room shows aligned view")
	main._on_button("replay")
	await _frames(1)
	_ck(not main.solved and main.turns_used == 0 and main.history.is_empty(), "replay restarts a solved room")

	# Wrong turn then undo and restart restore the exact opening faces.
	main._start_level(2, true)
	await _frames(2)
	lv0 = main.level
	var open_sig: String = "".join(PackedStringArray(E.initial_mirrors(lv0)))
	main._tap_at(_mirror_cell(lv0, 0))
	_ck(main.turns_used == 1 and main.history.size() == 1, "mirror tap consumes a turn")
	if not main.solved:
		main._on_button("undo")
		_ck(main.turns_used == 0 and main.history.is_empty() and "".join(PackedStringArray(main.mirror_chars)) == open_sig, "undo restores opening faces")
		main._tap_at(_mirror_cell(lv0, 0))
		main._on_button("restart")
		_ck(main.turns_used == 0 and "".join(PackedStringArray(main.mirror_chars)) == open_sig, "restart returns fresh room")

	# Anti-softlock: burn the budget on a par>=3 room, then undo or restart recovers.
	var burn_idx := -1
	for i in range(main.levels.size()):
		if int(main.levels[i].get("par", 0)) >= 3:
			burn_idx = i
			break
	_ck(burn_idx >= 0, "found par>=3 room for budget test")
	main._start_level(burn_idx, true)
	await _frames(2)
	var burn_lv: Dictionary = main.level
	var budget: int = int(burn_lv.get("budget", 7))
	for k in range(budget):
		if not main.solved and not main.failed:
			main._tap_at(_mirror_cell(burn_lv, 0))
	_ck(main.failed and not main.solved and main.turns_used == budget, "budget exhaustion fails the room")
	main._tap_at(_mirror_cell(burn_lv, 0))
	_ck(main.turns_used == budget, "failed room ignores taps")
	main._on_button("undo")
	_ck(not main.failed and main.turns_used == budget - 1, "undo recovers from exhausted beam")
	main._on_button("restart")
	_ck(not main.failed and main.turns_used == 0 and "".join(PackedStringArray(main.mirror_chars)) == "".join(PackedStringArray(E.initial_mirrors(burn_lv))), "restart recovers fresh faces")

	# Daily Lamp for 30 Dec 2026.
	_reset(false)
	main._on_button("daily")
	await _frames(3)
	_ck(main.screen == "game" and main.is_daily and str(main.level.get("key", "")) == "12-30", "daily starts 12-30 plate")
	await _solve_by_pointer(true)
	_ck(main.solved and str(main.progress["daily"].get("2026-12-30", "")) == main.run_rating, "daily solved and stamped")
	main._on_button("next")
	await _frames(2)
	_ck(main.screen == "title", "daily next returns title")
	main._on_button("daily")
	await _frames(2)
	_ck(main.screen == "game" and main.is_daily and main.solved, "completed daily reopens solved")
	main._on_button("to_title")
	await _frames(1)

	# Solve one room per gallery to unlock all 8 optics, also sweeping 6 room sizes.
	for ch in range(6):
		var idx := ch * 15
		main._start_level(idx, true)
		await _frames(2)
		_ck(main.cell_hits.size() == int(main.level.get("size", 5)) * int(main.level.get("size", 5)), "gallery %d hit zones match board" % ch)
		await _solve_by_pointer(false)
		_ck(main.solved and main.run_rating == E.RATING_CLEAN, "gallery %d opener solved clean" % ch)
	var seen_n := 0
	for l in main.lenses:
		if bool(main.progress["seen"].get(str(l.get("id", "")), false)):
			seen_n += 1
	_ck(seen_n == 6, "six gallery openers unlock six distinct optics")

	# Ledger navigation and continue.
	main._go_ledger(0)
	await _frames(2)
	_ck(main.screen == "ledger" and main.chapter_view == 0, "ledger opens")
	_ck(main.buttons.has("ch_prev") and main.buttons.has("ch_next") and main.buttons.has("lvl:0"), "ledger controls registered")
	main._on_button("ch_next")
	_ck(main.chapter_view == 1, "ledger next chapter")
	main._on_button("continue")
	await _frames(2)
	_ck(main.screen == "game" and main.level_index == 16, "continue skips solved chapter opener")

	# Codex pages, locked and unlocked detail.
	main._go_codex(0)
	await _frames(2)
	_ck(main.screen == "codex" and main.buttons.has("lens:0") and not main.buttons.has("lens:4"), "codex page 1 shows unlocked page-1 optics")
	main._on_button("codex_next")
	await _frames(1)
	_ck(main.codex_page == 1 and main.buttons.has("lens:7"), "codex page 2 lists optics 5-8")
	main._on_button("lens:7")
	await _frames(1)
	_ck(main.screen == "detail" and main.codex_detail == 7, "unlocked optic opens detail")
	main._on_button("detail_back2")
	await _frames(1)
	_ck(main.screen == "codex", "detail back returns codex")
	main._on_button("codex_prev")
	await _frames(1)
	main._on_button("lens:0")
	await _frames(1)
	_ck(main.screen == "detail" and main.codex_detail == 0, "optic 1 detail opens")
	main._on_button("detail_back")
	await _frames(1)
	main._on_button("to_title")
	await _frames(1)
	_ck(main.screen == "title", "codex returns title")

	# Settings: sound toggle stays in progress and survives save; erase arms then clears.
	main._on_button("settings")
	await _frames(2)
	_ck(main.screen == "settings", "settings opens")
	var before_sound: bool = main._sound_on()
	main._on_button("sound")
	_ck(main._sound_on() != before_sound, "sound toggles")
	var raw_after_sound = JSON.parse_string(FileAccess.get_file_as_string(main.SAVE_PATH))
	_ck(typeof(raw_after_sound) == TYPE_DICTIONARY and bool(raw_after_sound["settings"]["sound"]) == main._sound_on(), "sound setting persisted")
	main._on_button("erase")
	_ck(main.reset_armed_t > 0.0 and main.progress["solved"].size() > 0, "first erase arms without clearing")
	main._on_button("erase")
	await _frames(2)
	_ck(main.screen == "title" and main.progress["solved"].is_empty() and main.progress["seen"].is_empty(), "second erase clears progress and returns title")

	# Full 90-room UI sweep through pointer taps.
	_reset(false)
	for i in range(main.levels.size()):
		main._start_level(i, true)
		await _frames(1)
		await _solve_by_pointer(false)
		if not (main.solved and main.run_rating == E.RATING_CLEAN):
			_ck(false, "room %d sweep failed (solved=%s rating=%s)" % [i, str(main.solved), main.run_rating])
	_ck(E.count_solved(main.levels, main.progress["solved"]) == 90, "all 90 rooms solved in UI sweep")
	_ck(main.progress["seen"].size() == 8, "UI sweep unlocks all 8 optics")

	print("SMOKE %s %d checks, %d fails" % ["PASS" if fails == 0 else "FAIL", checks, fails])
	quit(0 if fails == 0 else 1)