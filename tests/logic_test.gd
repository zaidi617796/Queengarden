extends SceneTree

func _init() -> void:
    var fails := 0
    var f := FileAccess.open("res://data/levels90.json", FileAccess.READ)
    var levels = JSON.parse_string(f.get_as_text())
    if not (levels is Array) or levels.size() != 90:
        print("FAIL levels count")
        fails += 1
    var pattern := [5, 5, 5, 5, 6, 6, 6, 6, 7, 9]
    var kinds := ["easy", "easy", "easy", "easy", "med", "med", "med", "med", "hard", "boss"]
    var sigs := {}
    for i in levels.size():
        var rec: Dictionary = levels[i]
        var slot: int = int(i) % 10
        if int(rec["n"]) != pattern[slot]:
            print("FAIL size at level ", i + 1)
            fails += 1
        if str(rec["kind"]) != kinds[slot]:
            print("FAIL kind at level ", i + 1)
            fails += 1
        var sig := str(rec["reg"]) + "|" + str(rec["sol"])
        if sigs.has(sig):
            print("FAIL duplicate puzzle at level ", i + 1)
            fails += 1
        sigs[sig] = true
        var pz = PuzzleLogic.parse_puzzle(rec)
        var crowns := {}
        for r in int(pz["n"]):
            crowns[PuzzleLogic.key_of(r, int(pz["sol"][r]))] = 1
        if not PuzzleLogic.is_win(crowns, pz["reg"], int(pz["n"])):
            print("FAIL solution not a win at level ", i + 1)
            fails += 1
    var l1 = PuzzleLogic.parse_puzzle(levels[0])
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
    print("LOGIC TEST DONE fails=", fails)
    quit(1 if fails > 0 else 0)
