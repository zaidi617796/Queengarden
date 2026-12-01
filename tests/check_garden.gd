extends SceneTree
## Garden Queens — headless logic checks.
## Run: godot --headless --path . -s res://tests/check_garden.gd
## Cover: level table, generator exactly-one-solution (har size),
## region structure (connected, har bed me exactly ek solution queen),
## win detection, clash reasons (same row / column / colour bed /
## touching), blocked set (auto-cross ki bunyaad).

var passes := 0
var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		passes += 1
		print("PASS: ", name)
	else:
		failures += 1
		print("FAIL: ", name)

func _empty_cells(n: int) -> Array:
	var cells: Array = []
	for r in n:
		var row: Array = []
		row.resize(n)
		row.fill(0)
		cells.append(row)
	return cells

func _unique_regions(n: int) -> Array:
	var regions: Array = []
	for r in n:
		var row: Array = []
		for c in n:
			row.append(r * n + c)
		regions.append(row)
	return regions

func _init() -> void:
	# 1) Level table — web version jaisi: sizes + naam
	var sizes := [5, 5, 6, 6, 7, 7, 8, 8, 9, 10]
	var names := ["Seedling Bed", "Sprout Row", "Petal Path", "Rose Corner",
		"Tulip Terrace", "Ivy Wall", "Sunflower Field", "Lavender Walk",
		"Orchard Maze", "The Royal Garden"]
	check(GardenPuzzle.level_count() == 10, "10 levels")
	for i in 10:
		check(GardenPuzzle.level_size(i) == sizes[i] and GardenPuzzle.level_name(i) == names[i],
			"level %d = %s %d×%d" % [i + 1, names[i], sizes[i], sizes[i]])

	# 2) Generator: har size par exactly-one-solution + structure
	var reps := {5: 10, 6: 10, 7: 8, 8: 8, 9: 5, 10: 3}
	var rng := RandomNumberGenerator.new()
	for n in reps.keys():
		var unique_ok := true
		var struct_ok := true
		var worst_ms := 0
		for d in int(reps[n]):
			rng.seed = 555000 + n * 1000 + d
			var t0 := Time.get_ticks_msec()
			var gen := GardenPuzzle.generate(n, rng)
			worst_ms = maxi(worst_ms, int(Time.get_ticks_msec() - t0))
			var regions: Array = gen["regions"]
			var solution: Array = gen["solution"]
			# Solution valid placement? (har column ek dafa, koi touching nahi)
			var seen := {}
			for r in n:
				if seen.has(int(solution[r])):
					struct_ok = false
				seen[int(solution[r])] = true
				if r > 0 and absi(int(solution[r]) - int(solution[r - 1])) <= 1:
					struct_ok = false
			# Har region: maujood, connected, exactly ek solution queen
			for g in n:
				var cnt := 0
				var qcnt := 0
				for r in n:
					for c in n:
						if int(regions[r][c]) == g:
							cnt += 1
							if int(solution[r]) == c:
								qcnt += 1
				if cnt == 0 or qcnt != 1:
					struct_ok = false
				if not GardenPuzzle.region_connected(regions, n, g):
					struct_ok = false
			# Exactly one solution, aur wohi intended
			var res := GardenPuzzle.solve_all(regions, n, 2)
			if bool(res["blown"]) or (res["sols"] as Array).size() != 1 \
					or not GardenPuzzle._same_sol(res["sols"][0], solution):
				unique_ok = false
		check(struct_ok, "n=%d structure (valid placement, connected beds, 1 queen/bed) x%d" % [n, int(reps[n])])
		check(unique_ok, "n=%d exactly-one-solution x%d (worst gen %d ms)" % [n, int(reps[n]), worst_ms])

	# 3) Win detection
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 987654
	var gen5 := GardenPuzzle.generate(5, rng2)
	var reg5: Array = gen5["regions"]
	var sol5: Array = gen5["solution"]
	var cells := _empty_cells(5)
	check(not GardenPuzzle.is_win(cells, reg5, 5), "win: empty board is not a win")
	for r in 5:
		cells[r][int(sol5[r])] = 2
	check(GardenPuzzle.is_win(cells, reg5, 5), "win: full solution is a win")
	cells[0][int(sol5[0])] = 0
	check(not GardenPuzzle.is_win(cells, reg5, 5), "win: one queen missing is not a win")
	cells[0][int(sol5[0])] = 2
	cells[1][int(sol5[1])] = 0
	cells[1][int(sol5[0])] = 2 # row1 queen ko row0 ki column me — column clash
	check(not GardenPuzzle.is_win(cells, reg5, 5), "win: clashing board is not a win")

	# 4) Clash reasons — plain words
	var ureg := _unique_regions(5)
	var cc := _empty_cells(5)
	cc[0][0] = 2
	cc[0][3] = 2
	var info: Dictionary = GardenPuzzle.conflict_info(cc, ureg, 5)
	check((info["bad"] as Dictionary).size() == 2 and String(info["reason"]).contains("same row"), "reason: same row")
	cc = _empty_cells(5)
	cc[0][0] = 2
	cc[3][0] = 2
	info = GardenPuzzle.conflict_info(cc, ureg, 5)
	check((info["bad"] as Dictionary).size() == 2 and String(info["reason"]).contains("same column"), "reason: same column")
	var breg := _unique_regions(5)
	breg[0][0] = 7
	breg[2][2] = 7
	cc = _empty_cells(5)
	cc[0][0] = 2
	cc[2][2] = 2
	info = GardenPuzzle.conflict_info(cc, breg, 5)
	check((info["bad"] as Dictionary).size() == 2 and String(info["reason"]).contains("colour bed"), "reason: same colour bed")
	cc = _empty_cells(5)
	cc[0][0] = 2
	cc[1][1] = 2
	info = GardenPuzzle.conflict_info(cc, ureg, 5)
	check((info["bad"] as Dictionary).size() == 2 and String(info["reason"]).contains("touching"), "reason: touching")
	cc = _empty_cells(5)
	cc[0][0] = 2
	cc[2][3] = 2
	info = GardenPuzzle.conflict_info(cc, ureg, 5)
	check((info["bad"] as Dictionary).is_empty(), "no clash for legal pair")

	# 5) Blocked set (auto-cross)
	cc = _empty_cells(5)
	cc[2][2] = 2
	var blocked := GardenPuzzle.blocked_set(cc, ureg, 5)
	check(blocked.has(Vector2i(2, 0)) and blocked.has(Vector2i(0, 2)), "blocked: row + column")
	check(blocked.has(Vector2i(1, 1)) and blocked.has(Vector2i(3, 3)), "blocked: touching squares")
	check(not blocked.has(Vector2i(2, 2)), "blocked: queen square itself excluded")
	check(not blocked.has(Vector2i(0, 0)) and not blocked.has(Vector2i(4, 4)), "blocked: far squares stay open")
	var done := GardenPuzzle.done_units(cc, ureg, 5, {})
	check((done["rows"] as Dictionary).has(2) and (done["cols"] as Dictionary).has(2), "done units: queen row/col complete")

	# 6) Daily challenge — deterministic, solver-verified unique, streak math
	var dp1 := Daily.puzzle_for_date("2026-12-01")
	var dp2 := Daily.puzzle_for_date("2026-12-01")
	check(not dp1.is_empty() and (dp1["regions"] as Array).size() == Daily.SIZE, "daily: 7x7 puzzle generated")
	check(str(dp1["regions"]) == str(dp2["regions"]) and str(dp1["solution"]) == str(dp2["solution"]), "daily: same date = same puzzle")
	var dres := GardenPuzzle.solve_all(dp1["regions"], Daily.SIZE, 2)
	check(not bool(dres["blown"]) and (dres["sols"] as Array).size() == 1 and GardenPuzzle._same_sol(dres["sols"][0], dp1["solution"]), "daily: exactly one solution (solver verified)")
	var dst := Daily.updated_daily({"streak": 0, "last_done": "", "history": {}}, "2026-12-01")
	check(int(dst["streak"]) == 1, "daily: first completion streak = 1")
	dst = Daily.updated_daily(dst, "2026-12-02")
	check(int(dst["streak"]) == 2, "daily: consecutive day streak = 2")
	dst = Daily.updated_daily(dst, "2026-12-02")
	check(int(dst["streak"]) == 2 and Daily.done_on(dst, "2026-12-02"), "daily: same day twice — no double count")
	dst = Daily.updated_daily(dst, "2026-12-05")
	check(int(dst["streak"]) == 1, "daily: gap resets streak to 1")
	check(Daily.live_streak(dst, "2026-12-06") == 1 and Daily.live_streak(dst, "2026-12-08") == 0, "daily: live streak kal tak zinda, phir 0")
	var seven := Daily.last_seven(dst, "2026-12-05")
	check(seven.size() == 7 and bool(seven[6]["today"]) and bool(seven[6]["done"]), "daily: last-seven calendar shape")

	# 7) i18n — dono languages; coach/teacher strings bilkul nahi
	check(L.lookup("en", "play") == "Play" and L.lookup("ur", "play") == "کھیلیں", "i18n: play EN/UR")
	check(L.lookup("ur", "hint") == "اشارہ" and L.lookup("en", "daily") == "Daily Challenge", "i18n: hint/daily EN/UR")
	var no_coach := true
	for lang in ["en", "ur"]:
		for k in (L.STR[lang] as Dictionary).keys():
			if String(k).contains("coach") or String(k).contains("teach"):
				no_coach = false
	check(no_coach, "i18n: coach/teacher strings maujood nahi")

	print("RESULT: %d passed, %d failed" % [passes, failures])
	quit(1 if failures > 0 else 0)
