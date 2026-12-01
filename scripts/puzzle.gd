class_name GardenPuzzle
extends RefCounted
## Garden Queens — puzzle generator + solver + board logic.
## Web version (garden-queens-upgraded) ke algorithm ka faithful port:
## random placement → regions grow → repair until exactly ONE solution.
## Cells: 0 = empty, 1 = ✕ mark, 2 = queen. Regions: 2D int array.
## Solution: Array[int], solution[r] = queen column of row r.

const LEVELS: Array = [
	{"n": 5, "name": "Seedling Bed"},
	{"n": 5, "name": "Sprout Row"},
	{"n": 6, "name": "Petal Path"},
	{"n": 6, "name": "Rose Corner"},
	{"n": 7, "name": "Tulip Terrace"},
	{"n": 7, "name": "Ivy Wall"},
	{"n": 8, "name": "Sunflower Field"},
	{"n": 8, "name": "Lavender Walk"},
	{"n": 9, "name": "Orchard Maze"},
	{"n": 10, "name": "The Royal Garden"},
]

static func level_count() -> int:
	return LEVELS.size()

static func level_size(idx: int) -> int:
	return int(LEVELS[idx]["n"])

static func level_name(idx: int) -> String:
	return String(LEVELS[idx]["name"])

# ------------------------------------------------------------------
# Generator
# ------------------------------------------------------------------

static func _shuffle(a: Array, rng: RandomNumberGenerator) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t
	return a

static func _random_placement(n: int, rng: RandomNumberGenerator) -> Array:
	for attempt in 800:
		var cols: Array = []
		for i in n:
			cols.append(i)
		_shuffle(cols, rng)
		var ok := true
		for r in range(1, n):
			if absi(int(cols[r]) - int(cols[r - 1])) <= 1:
				ok = false
				break
		if ok:
			return cols
	return []

static func _grow_regions(n: int, placement: Array, rng: RandomNumberGenerator) -> Array:
	var regions: Array = []
	for r in n:
		var row: Array = []
		row.resize(n)
		row.fill(-1)
		regions.append(row)
	for r in n:
		regions[r][int(placement[r])] = r
	var remaining := n * n - n
	var guard := 0
	var dirs := [[1, 0], [-1, 0], [0, 1], [0, -1]]
	while remaining > 0 and guard < 20000:
		guard += 1
		var reg := rng.randi_range(0, n - 1)
		var mine: Array = []
		for r in n:
			for c in n:
				if int(regions[r][c]) == reg:
					mine.append([r, c])
		if mine.is_empty():
			continue
		var cell: Array = mine[rng.randi_range(0, mine.size() - 1)]
		var d: Array = dirs[rng.randi_range(0, 3)]
		var nr := int(cell[0]) + int(d[0])
		var nc := int(cell[1]) + int(d[1])
		if nr < 0 or nc < 0 or nr >= n or nc >= n:
			continue
		if int(regions[nr][nc]) != -1:
			continue
		regions[nr][nc] = reg
		remaining -= 1
	if remaining != 0:
		return []
	return regions

# Collect up to `limit` solutions; node budget guards big boards.
# Returns {sols: Array, blown: bool}.
static func solve_all(regions: Array, n: int, limit: int) -> Dictionary:
	var st := {
		"sols": [], "sol": [], "used_col": [], "used_reg": [],
		"nodes": 0, "blown": false, "limit": limit,
	}
	st["sol"].resize(n)
	st["sol"].fill(-1)
	st["used_col"].resize(n)
	st["used_col"].fill(false)
	st["used_reg"].resize(n)
	st["used_reg"].fill(false)
	_bt_all(st, regions, n, 0)
	return {"sols": st["sols"], "blown": st["blown"]}

static func _bt_all(st: Dictionary, regions: Array, n: int, r: int) -> void:
	if st["sols"].size() >= int(st["limit"]) or bool(st["blown"]):
		return
	st["nodes"] = int(st["nodes"]) + 1
	if int(st["nodes"]) > 300000:
		st["blown"] = true
		return
	if r == n:
		st["sols"].append(st["sol"].duplicate())
		return
	for c in n:
		if bool(st["used_col"][c]) or bool(st["used_reg"][int(regions[r][c])]):
			continue
		if r > 0 and absi(int(st["sol"][r - 1]) - c) <= 1:
			continue
		st["sol"][r] = c
		st["used_col"][c] = true
		st["used_reg"][int(regions[r][c])] = true
		_bt_all(st, regions, n, r + 1)
		st["sol"][r] = -1
		st["used_col"][c] = false
		st["used_reg"][int(regions[r][c])] = false
		if st["sols"].size() >= int(st["limit"]) or bool(st["blown"]):
			return

# Backtracking solver with optional fixed queens (fixed[r] = col or -1).
# Returns {count: int (-1 = budget blown), sol: Array or []}.
static func solve_fixed(regions: Array, n: int, limit: int, fixed: Array) -> Dictionary:
	var sol: Array = []
	sol.resize(n)
	sol.fill(-1)
	var used_col: Array = []
	used_col.resize(n)
	used_col.fill(false)
	var used_reg: Array = []
	used_reg.resize(n)
	used_reg.fill(false)
	for r in n:
		if int(fixed[r]) >= 0:
			var c := int(fixed[r])
			if used_col[c] or used_reg[int(regions[r][c])]:
				return {"count": 0, "sol": []}
			if r > 0 and int(sol[r - 1]) >= 0 and absi(int(sol[r - 1]) - c) <= 1:
				return {"count": 0, "sol": []}
			sol[r] = c
			used_col[c] = true
			used_reg[int(regions[r][c])] = true
	var st := {"count": 0, "first": [], "nodes": 0, "blown": false,
		"limit": limit, "sol": sol, "used_col": used_col, "used_reg": used_reg}
	_bt_fixed(st, regions, n, 0)
	if bool(st["blown"]):
		return {"count": -1, "sol": []}
	return {"count": int(st["count"]), "sol": st["first"]}

static func _bt_fixed(st: Dictionary, regions: Array, n: int, r: int) -> void:
	if int(st["count"]) >= int(st["limit"]) or bool(st["blown"]):
		return
	st["nodes"] = int(st["nodes"]) + 1
	if int(st["nodes"]) > 60000:
		st["blown"] = true
		return
	if r == n:
		st["count"] = int(st["count"]) + 1
		if (st["first"] as Array).is_empty():
			st["first"] = (st["sol"] as Array).duplicate()
		return
	if int(st["sol"][r]) >= 0:
		_bt_fixed(st, regions, n, r + 1)
		return
	for c in n:
		if bool(st["used_col"][c]):
			continue
		var reg := int(regions[r][c])
		if bool(st["used_reg"][reg]):
			continue
		if r > 0 and int(st["sol"][r - 1]) >= 0 and absi(int(st["sol"][r - 1]) - c) <= 1:
			continue
		if r + 1 < n and int(st["sol"][r + 1]) >= 0 and absi(int(st["sol"][r + 1]) - c) <= 1:
			continue
		st["sol"][r] = c
		st["used_col"][c] = true
		st["used_reg"][reg] = true
		_bt_fixed(st, regions, n, r + 1)
		st["sol"][r] = -1
		st["used_col"][c] = false
		st["used_reg"][reg] = false
		if int(st["count"]) >= int(st["limit"]) or bool(st["blown"]):
			return

static func region_connected(regions: Array, n: int, reg: int, skip: Vector2i = Vector2i(-1, -1)) -> bool:
	var cells: Array = []
	for r in n:
		for c in n:
			if int(regions[r][c]) == reg and not (skip.x == r and skip.y == c):
				cells.append(Vector2i(r, c))
	if cells.is_empty():
		return false
	var seen := {}
	var stack: Array = [cells[0]]
	seen[cells[0]] = true
	var cnt := 0
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not stack.is_empty():
		var cur: Vector2i = stack.pop_back()
		cnt += 1
		for d in dirs:
			var nr := cur.x + d.x
			var nc := cur.y + d.y
			if nr < 0 or nc < 0 or nr >= n or nc >= n:
				continue
			if int(regions[nr][nc]) != reg:
				continue
			if skip.x == nr and skip.y == nc:
				continue
			var k := Vector2i(nr, nc)
			if not seen.has(k):
				seen[k] = true
				stack.append(k)
	return cnt == cells.size()

# Repair grown regions until the intended solution is the only one:
# move a rival solution's queen-square into a neighbouring bed.
static func _repair_regions(regions_in: Array, n: int, intended: Array, rng: RandomNumberGenerator) -> Array:
	var regions: Array = regions_in.duplicate(true)
	for iter in 120:
		var res := solve_all(regions, n, 2)
		if bool(res["blown"]):
			return []
		var sols: Array = res["sols"]
		if sols.size() == 1:
			return regions
		var alt: Array = sols[0]
		if _same_sol(sols[0], intended):
			alt = sols[1]
		var donors: Array = []
		for r in n:
			if int(alt[r]) != int(intended[r]):
				donors.append([r, int(alt[r])])
		_shuffle(donors, rng)
		var moved := false
		for di in donors.size():
			if moved:
				break
			var a2: Array = donors[di]
			var g2 := int(regions[int(a2[0])][int(a2[1])])
			for r2 in n:
				if r2 == int(a2[0]):
					continue
				var g1 := int(regions[r2][int(alt[r2])])
				if g1 == g2:
					continue
				var adj := false
				for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
					var nr := int(a2[0]) + int(d[0])
					var nc := int(a2[1]) + int(d[1])
					if nr >= 0 and nc >= 0 and nr < n and nc < n and int(regions[nr][nc]) == g1:
						adj = true
						break
				if not adj:
					continue
				if not region_connected(regions, n, g2, Vector2i(int(a2[0]), int(a2[1]))):
					continue
				regions[int(a2[0])][int(a2[1])] = g1
				moved = true
				break
		if not moved:
			return []
	return []

static func _same_sol(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if int(a[i]) != int(b[i]):
			return false
	return true

# Returns {regions, solution} — unique-solution puzzle (fallback bhi
# hamesha solvable hota hai: solution = grown placement).
static func generate(n: int, rng: RandomNumberGenerator) -> Dictionary:
	var max_attempts := 300 if n >= 9 else 60
	var fallback := {}
	for attempt in max_attempts:
		var placement := _random_placement(n, rng)
		if placement.is_empty():
			continue
		var regions := _grow_regions(n, placement, rng)
		if regions.is_empty():
			continue
		if fallback.is_empty():
			fallback = {"regions": regions, "solution": placement}
		var repaired := _repair_regions(regions, n, placement, rng)
		if not repaired.is_empty():
			return {"regions": repaired, "solution": placement}
	return fallback

# ------------------------------------------------------------------
# Board state logic (cells / regions par)
# ------------------------------------------------------------------

static func queen_positions(cells: Array, n: int) -> Array:
	var qs: Array = []
	for r in n:
		for c in n:
			if int(cells[r][c]) == 2:
				qs.append(Vector2i(r, c))
	return qs

# {bad: Dictionary(Vector2i->bool), reason: String} — pehli wajah plain
# words me: "same row" / "same column" / "same colour bed" / "touching".
static func conflict_info(cells: Array, regions: Array, n: int) -> Dictionary:
	var qs := queen_positions(cells, n)
	var bad := {}
	var reason := ""
	for i in qs.size():
		for j in range(i + 1, qs.size()):
			var a: Vector2i = qs[i]
			var b: Vector2i = qs[j]
			var why := ""
			if a.x == b.x:
				why = "They are in the same row — each row holds only one queen."
			elif a.y == b.y:
				why = "They are in the same column — each column holds only one queen."
			elif int(regions[a.x][a.y]) == int(regions[b.x][b.y]):
				why = "They share a colour bed — each bed holds only one queen."
			elif absi(a.x - b.x) <= 1 and absi(a.y - b.y) <= 1:
				why = "They are touching — queens may never sit side by side, not even at the corners."
			if why != "":
				bad[a] = true
				bad[b] = true
				if reason == "":
					reason = why
	return {"bad": bad, "reason": reason}

# Squares blocked by current queens (row, column, bed, touching) —
# queen wale squares khud shamil nahi. Auto-cross isi set ko dikhata hai.
static func blocked_set(cells: Array, regions: Array, n: int) -> Dictionary:
	var set := {}
	var qs := queen_positions(cells, n)
	for q in qs:
		for r in n:
			for c in n:
				if r == q.x or c == q.y \
						or int(regions[r][c]) == int(regions[q.x][q.y]) \
						or (absi(r - q.x) <= 1 and absi(c - q.y) <= 1):
					set[Vector2i(r, c)] = true
	for q in qs:
		set.erase(q)
	return set

# Rows / columns / beds that already hold a (non-clashing) queen —
# gold crown isi par banta hai.
static func done_units(cells: Array, regions: Array, n: int, bad: Dictionary) -> Dictionary:
	var rows := {}
	var cols := {}
	var regs := {}
	for q in queen_positions(cells, n):
		if bad.has(q):
			continue
		rows[q.x] = true
		cols[q.y] = true
		regs[int(regions[q.x][q.y])] = true
	return {"rows": rows, "cols": cols, "regs": regs}

static func is_win(cells: Array, regions: Array, n: int) -> bool:
	if queen_positions(cells, n).size() != n:
		return false
	return (conflict_info(cells, regions, n)["bad"] as Dictionary).is_empty()

# Units: rows, columns, colour beds — teach/hint ke liye.
static func units_list(regions: Array, n: int) -> Array:
	var units: Array = []
	for r in n:
		var row: Array = []
		for c in n:
			row.append(Vector2i(r, c))
		units.append({"name": "row %d" % (r + 1), "cells": row})
	for c in n:
		var col: Array = []
		for r in n:
			col.append(Vector2i(r, c))
		units.append({"name": "column %d" % (c + 1), "cells": col})
	var by_reg := {}
	for r in n:
		for c in n:
			var g := int(regions[r][c])
			if not by_reg.has(g):
				by_reg[g] = []
			by_reg[g].append(Vector2i(r, c))
	for g in by_reg.keys():
		units.append({"name": "colour bed", "cells": by_reg[g]})
	return units

static func candidates_of(unit: Dictionary, cells: Array, blocked: Dictionary) -> Array:
	var out: Array = []
	for cell in unit["cells"]:
		if int(cells[cell.x][cell.y]) == 0 and not blocked.has(cell):
			out.append(cell)
	return out

static func fixed_from_queens(cells: Array, n: int, extra: Vector2i = Vector2i(-1, -1)) -> Array:
	var fixed: Array = []
	fixed.resize(n)
	fixed.fill(-1)
	for q in queen_positions(cells, n):
		fixed[q.x] = q.y
	if extra.x >= 0:
		fixed[extra.x] = extra.y
	return fixed
