class_name PuzzleLogic
extends RefCounted

static func parse_puzzle(rec: Dictionary) -> Dictionary:
    var n := int(rec["n"])
    var rows: PackedStringArray = str(rec["reg"]).split("/")
    var reg: Array = []
    for r in n:
        var row: Array = []
        for c in n:
            row.append(int(rows[r].substr(c, 1)))
        reg.append(row)
    var sol: Array = []
    var solstr := str(rec["sol"])
    for i in n:
        sol.append(int(solstr.substr(i, 1)))
    return {"n": n, "reg": reg, "sol": sol}

static func key_of(r: int, c: int) -> String:
    return str(r) + "," + str(c)

static func parse_key(key: String) -> Array:
    var p: PackedStringArray = key.split(",")
    return [int(p[0]), int(p[1])]

static func is_touching(r1: int, c1: int, r2: int, c2: int) -> bool:
    return r1 == r2 or c1 == c2 or maxi(abs(r1 - r2), abs(c1 - c2)) < 2

static func would_clash(crowns: Dictionary, r: int, c: int, reg: Array = []) -> bool:
    for key in crowns.keys():
        var p := parse_key(str(key))
        if is_touching(r, c, int(p[0]), int(p[1])):
            return true
        if not reg.is_empty() and int(reg[r][c]) == int(reg[int(p[0])][int(p[1])]):
            return true
    return false

static func clash_pairs(crowns: Dictionary, reg: Array = []) -> int:
    var keys := crowns.keys()
    var pairs := 0
    for i in keys.size():
        for j in range(i + 1, keys.size()):
            var a := parse_key(str(keys[i]))
            var b := parse_key(str(keys[j]))
            if is_touching(int(a[0]), int(a[1]), int(b[0]), int(b[1])):
                pairs += 1
            elif not reg.is_empty() and int(reg[int(a[0])][int(a[1])]) == int(reg[int(b[0])][int(b[1])]):
                pairs += 1
    return pairs

static func regions_ok(crowns: Dictionary, reg: Array) -> bool:
    var seen := {}
    for key in crowns.keys():
        var p := parse_key(str(key))
        var rg: int = reg[int(p[0])][int(p[1])]
        if seen.has(rg):
            return false
        seen[rg] = true
    return true

static func is_win(crowns: Dictionary, reg: Array, n: int) -> bool:
    return crowns.size() == n and clash_pairs(crowns) == 0 and regions_ok(crowns, reg)
