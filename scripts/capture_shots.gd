extends SceneTree
## Deterministic screenshot and pointer-hit driver for Compile Errors: The Crooked Beam.
## Run: TCB_SHOT_DIR=shots godot --path . --resolution 360x640 --script scripts/capture_shots.gd

const E = preload("res://scripts/engine.gd")

var main: Control
var out_dir := ""
var tag := ""
var pointer_ok := false


func _initialize() -> void:
	out_dir = OS.get_environment("TCB_SHOT_DIR")
	if out_dir == "":
		out_dir = "res://shots"
	tag = OS.get_environment("TCB_SHOT_TAG")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _shot(file_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img: Image = get_root().get_texture().get_image()
	var path := out_dir.path_join(file_name)
	var err := img.save_png(path)
	print("SHOT ", tag, " ", file_name, " ", img.get_width(), "x", img.get_height(), " err=", err)


func _reset_progress(sound_on: bool = false) -> void:
	main.progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {},
		"settings": {"sound": sound_on}, "current": 0}
	main._normalize_progress()


func _hit_idx(idx: int) -> void:
	for h in main.cell_hits:
		if int(h["idx"]) == idx:
			main._pointer_down((h["rect"] as Rect2).get_center())
			return


func _mirror_cell(lv: Dictionary, mi: int) -> int:
	var n: int = int(lv.get("size", 5))
	var p: Array = (lv.get("mirrors", []) as Array)[mi]
	return int(p[0]) * n + int(p[1])


func _apply_first_correct_turn() -> void:
	var lv: Dictionary = main.level
	var sol := str(lv.get("solution", ""))
	for mi in range(sol.length()):
		if str(main.mirror_chars[mi]) != sol.substr(mi, 1):
			_hit_idx(_mirror_cell(lv, mi))
			return


func _solve_pointer() -> void:
	var lv: Dictionary = main.level
	var sol := str(lv.get("solution", ""))
	for mi in range(sol.length()):
		if str(main.mirror_chars[mi]) != sol.substr(mi, 1):
			_hit_idx(_mirror_cell(lv, mi))
			await _frames(1)


func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	main = scene.instantiate()
	get_root().add_child(main)
	await _frames(3)
	main.today_override = "2026-12-30"
	_reset_progress(false)
	main._go_title()
	main.clock_t = 0.85
	await _frames(2)
	await _shot("01_title.png")

	# Room 1 fresh.
	main._start_level(0, true)
	await _frames(3)
	await _shot("02_room_01_fresh.png")

	# Room 4 (par 2) after one correct turn: beam turns, some lamps lit.
	main._start_level(3, true)
	await _frames(3)
	_apply_first_correct_turn()
	main.tap_pulse_t = 0.0
	await _frames(3)
	await _shot("03_room_04_mid.png")

	# Finish room 4 through pointer taps.
	await _solve_pointer()
	var solved_ptr: bool = bool(main.solved) and str(main.stored_rating) == E.RATING_CLEAN
	await _shot("04_room_04_solved.png")

	# Pointer sanity on room 2: tap a mirror, then pointer UNDO restores opening faces.
	main._start_level(1, true)
	await _frames(3)
	var lv1: Dictionary = main.level
	var open_sig: String = "".join(PackedStringArray(main.mirror_chars))
	_hit_idx(_mirror_cell(lv1, 0))
	var turn_ok: bool = main.turns_used == 1
	main._pointer_down((main.buttons["undo"] as Rect2).get_center())
	var undo_ok: bool = main.turns_used == 0 and "".join(PackedStringArray(main.mirror_chars)) == open_sig
	print("POINTER ", tag, " solve=", solved_ptr, " turn=", turn_ok, " undo=", undo_ok)
	pointer_ok = solved_ptr and turn_ok and undo_ok

	# Gallery II opener, room 16, with one correct turn turned.
	main._start_level(15, true)
	await _frames(3)
	_apply_first_correct_turn()
	main.tap_pulse_t = 0.0
	await _frames(3)
	await _shot("05_room_16_gallery2.png")

	# Gallery IV, room 46 fresh (7x7).
	main._start_level(45, true)
	await _frames(3)
	await _shot("06_room_46_gallery4.png")

	# Final room 90 fresh (8x8, ten mirrors).
	main._start_level(89, true)
	await _frames(3)
	await _shot("07_room_90_final.png")

	# Ledger with believable progress in gallery II.
	_reset_progress(false)
	for i in [0, 1, 2, 4, 5, 6, 7]:
		main.progress["solved"][str(i)] = true
		main.progress["ratings"][str(i)] = E.RATING_CLEAN if i % 3 != 1 else E.RATING_STEADY
	for i in [15, 16, 18, 19]:
		main.progress["solved"][str(i)] = true
		main.progress["ratings"][str(i)] = E.RATING_CLEAN if i != 16 else E.RATING_LATE
	main._go_ledger(1)
	await _frames(3)
	await _shot("08_ledger_gallery2.png")

	# Codex page 1: first four optics filed.
	_reset_progress(false)
	for lid in ["quarter", "beam", "lamp", "turn", "gallery", "crown", "return"]:
		main.progress["seen"][lid] = true
	main._go_codex(0)
	await _frames(3)
	await _shot("09_codex_p1.png")

	# Codex page 2: evening lamp still locked.
	main._go_codex(1)
	await _frames(3)
	await _shot("10_codex_p2.png")

	# Optic file: THE RETURN PATH.
	main._go_detail(5)
	await _frames(3)
	await _shot("11_optic_file.png")

	# Manual.
	main._go_manual("title")
	await _frames(3)
	await _shot("12_manual.png")

	# Daily Lamp for 30 Dec 2026 with one correct turn.
	main._go_title()
	main._start_daily()
	await _frames(2)
	_apply_first_correct_turn()
	main.tap_pulse_t = 0.0
	await _frames(3)
	await _shot("13_daily_lamp.png")

	# Settings.
	main.progress["settings"]["sound"] = true
	main._go_settings()
	await _frames(3)
	await _shot("14_settings.png")

	# Clean demo save.
	_reset_progress(true)
	main._write_save()
	await _frames(1)
	print("CAPTURE DONE ", tag, " pointer_ok=", pointer_ok)
	quit(0 if pointer_ok else 2)