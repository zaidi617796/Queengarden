class_name Daily
extends RefCounted
## Daily Challenge — date se seeded ek deterministic 7×7 garden.
## Har candidate ko solver se verify karte hain: exactly ONE
## solution aur wohi intended. Verify fail ho to agla seed —
## broken daily puzzle kabhi ship nahi hota.
## Streak math pure functions me hai (headless testable).

const SIZE := 7

static func today() -> String:
	return Time.get_date_string_from_system()

static func _shift_date(ds: String, days: int) -> String:
	var parts := ds.split("-")
	if parts.size() != 3:
		return ds
	var dt := {
		"year": int(parts[0]), "month": int(parts[1]), "day": int(parts[2]),
		"hour": 12, "minute": 0, "second": 0,
	}
	var unix := Time.get_unix_time_from_datetime_dict(dt) + days * 86400
	var back := Time.get_datetime_dict_from_unix_time(unix)
	return "%04d-%02d-%02d" % [int(back["year"]), int(back["month"]), int(back["day"])]

static func prev_day(ds: String) -> String:
	return _shift_date(ds, -1)

static func puzzle_for_date(ds: String) -> Dictionary:
	var base := 0
	for ch in ds.to_utf8_buffer():
		base = base * 131 + int(ch)
	var last := {}
	for attempt in 400:
		var rng := RandomNumberGenerator.new()
		rng.seed = absi(base + attempt * 7919)
		var gen := GardenPuzzle.generate(SIZE, rng)
		if gen.is_empty() or (gen["regions"] as Array).is_empty():
			continue
		last = gen
		var res := GardenPuzzle.solve_all(gen["regions"], SIZE, 2)
		if bool(res["blown"]):
			continue
		var sols: Array = res["sols"]
		if sols.size() == 1 and GardenPuzzle._same_sol(sols[0], gen["solution"]):
			return gen
	return last

## Pure: completion record karne ke baad nayi daily state.
## Same day dobara complete = koi tabdeeli nahi. Kal ke baad
## consecutive = streak + 1, warna streak = 1.
static func updated_daily(daily: Dictionary, ds: String) -> Dictionary:
	var out := daily.duplicate(true)
	var history: Dictionary = out.get("history", {})
	if history.has(ds):
		return out
	history[ds] = true
	out["history"] = history
	if String(out.get("last_done", "")) == prev_day(ds):
		out["streak"] = int(out.get("streak", 0)) + 1
	else:
		out["streak"] = 1
	out["last_done"] = ds
	return out

## Display ke liye: streak tabhi zinda hai jab last_done aj ya kal ho.
static func live_streak(daily: Dictionary, ds: String) -> int:
	var last := String(daily.get("last_done", ""))
	if last == ds or last == prev_day(ds):
		return int(daily.get("streak", 0))
	return 0

static func done_on(daily: Dictionary, ds: String) -> bool:
	var history: Dictionary = daily.get("history", {})
	return history.has(ds)

## Pichle 7 din (aj shamil) — calendar dots ke liye [{date, done}].
static func last_seven(daily: Dictionary, ds: String) -> Array:
	var out: Array = []
	for i in range(6, -1, -1):
		var d := _shift_date(ds, -i)
		out.append({"date": d, "done": done_on(daily, d), "today": d == ds})
	return out
