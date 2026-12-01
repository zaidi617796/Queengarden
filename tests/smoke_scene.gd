extends SceneTree
## Scene smoke: main scene load, level 1 start, tap + undo +
## auto-cross state, hint, level 10 start.
## Run: godot --headless --path . -s res://tests/smoke_scene.gd

func _init() -> void:
	_run()

func _run() -> void:
	await process_frame
	await process_frame
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main._on_level_selected(0)
	await process_frame
	await process_frame
	await process_frame
	var game = main.screens["game"]
	print("SMOKE L1: n=", game.n, " regions=", game.regions.size(), " solution=", game.solution.size())
	# Ek tap — queen place, phir undo
	game._on_tap(0, 0)
	await process_frame
	var after_tap: int = game.cells[0][0]
	var undo_size: int = game.undo_stack.size()
	game._on_undo()
	await process_frame
	print("SMOKE TAP: cell=", after_tap, " undo_stack=", undo_size, " after_undo=", game.cells[0][0])
	# Auto-cross toggle state Save se (autoload ko node se lo —
	# -s wale SceneTree script me autoload naam compile nahi hota)
	var save_node = root.get_node("Save")
	var ac_before: bool = save_node.auto_cross
	game._on_autocross()
	print("SMOKE AC: ", ac_before, " -> ", save_node.auto_cross)
	game._on_autocross()
	# Hint ek queen place karta hai
	game._on_hint()
	await process_frame
	print("SMOKE HINT: queens=", GardenPuzzle.queen_positions(game.cells, game.n).size(), " hints_used=", game.hints_used)
	# Level 10 (sab se bara board)
	main._on_level_selected(9)
	await process_frame
	await process_frame
	await process_frame
	game = main.screens["game"]
	print("SMOKE L10: n=", game.n, " regions=", game.regions.size())
	# Screens: menu / levels / game / howto / settings sab maujood
	print("SMOKE SCREENS: ", main.screens.keys())
	# Resume round-trip (set -> persist -> reload -> get -> clear)
	var fake := {"regions": [[0]], "solution": [0], "cells": [[2]], "moves": 3, "clashes": 1, "seconds": 42, "hints": 1}
	save_node.set_resume(4, fake)
	save_node.load_data()
	var back_res: Dictionary = save_node.get_resume(4)
	print("SMOKE RESUME: moves=", back_res.get("moves", -1), " cells=", back_res.get("cells", []))
	save_node.clear_resume(4)
	print("SMOKE RESUME CLEARED: ", save_node.get_resume(4).is_empty())
	# Daily challenge: start, solution bharo, jeet record hoti hai
	main._on_daily()
	await process_frame
	await process_frame
	game = main.screens["game"]
	print("SMOKE DAILY: n=", game.n, " daily_mode=", game.daily_mode, " regions=", game.regions.size())
	for r in game.n:
		game.cells[r][int(game.solution[r])] = 2
	game._check_win()
	await process_frame
	print("SMOKE DAILY DONE: last_done=", save_node.daily.get("last_done", ""), " streak=", save_node.daily.get("streak", 0))
	print("SMOKE OK")
	quit(0)
