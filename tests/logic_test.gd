extends SceneTree

func _init() -> void:
    var fails := 0
    var f := FileAccess.open("res://data/puzzles.json", FileAccess.READ)
    var data = JSON.parse_string(f.get_as_text())
    for d in ["easy", "med", "hard"]:
        if data[d].size() != 20:
            print("FAIL count ", d, " = ", data[d].size())
            fails += 1
    if data["daily"].size() < 1:
        print("FAIL daily pool empty")
        fails += 1
    var expect := {"easy": 5, "med": 7, "hard": 9}
    for d in expect.keys():
        for rec in data[d]:
            var pz = PuzzleLogic.parse_puzzle(rec)
            if int(pz["n"]) != int(expect[d]):
                print("FAIL size ", d)
                fails += 1
            var crowns := {}
            for r in int(pz["n"]):
                crowns[PuzzleLogic.key_of(r, int(pz["sol"][r]))] = 1
            if not PuzzleLogic.is_win(crowns, pz["reg"], int(pz["n"])):
                print("FAIL solution not a win: ", d)
                fails += 1
    for rec in data["daily"]:
        if int(rec["n"]) != 6:
            print("FAIL daily size")
            fails += 1
        var pz2 = PuzzleLogic.parse_puzzle(rec)
        var cw := {}
        for r in 6:
            cw[PuzzleLogic.key_of(r, int(pz2["sol"][r]))] = 1
        if not PuzzleLogic.is_win(cw, pz2["reg"], 6):
            print("FAIL daily solution")
            fails += 1
    var l1 = PuzzleLogic.parse_puzzle(data["easy"][0])
    print("L1 reg row2: ", l1["reg"][2])
    var c1 := {PuzzleLogic.key_of(0, 0): 1}
    if not PuzzleLogic.would_clash(c1, 0, 2):
        print("FAIL: same row not a clash")
        fails += 1
    if PuzzleLogic.would_clash(c1, 2, 1):
        print("FAIL: region-only counted as clash")
        fails += 1
    if not PuzzleLogic.would_clash(c1, 1, 1):
        print("FAIL: diagonal touch not a clash")
        fails += 1
    if PuzzleLogic.clash_pairs(c1) != 0:
        print("FAIL: pairs on single crown")
        fails += 1
    var c2 := {PuzzleLogic.key_of(0, 0): 1, PuzzleLogic.key_of(0, 2): 1}
    if PuzzleLogic.clash_pairs(c2) != 1:
        print("FAIL: pair count")
        fails += 1
    print("LOGIC TEST DONE fails=", fails)
    quit(1 if fails > 0 else 0)
