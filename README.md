# Garden Queens

A calm logic-garden game for Android, built in Godot 4.3.
Package: `com.zgofficial.queengarden`

Place exactly one queen in every row, column and colour bed —
and no two queens may touch, not even at the corners.

- 10 levels, 5×5 "Seedling Bed" → 10×10 "The Royal Garden", each
  unlocking the next; 1–3 stars per finish (★★★ on your own,
  ★★ with a hint, ★ with the teacher)
- Every garden is generated with exactly ONE solution (placement →
  grown colour beds → repair until the solver finds a single answer)
- Auto-cross: squares your queens block fade to ✕ by themselves
  (toggleable — turn it off for the full workout)
- Teach me a move: real step-by-step deduction — crosses out what
  your queens block, then finds the bed/row/column with one square
  left, in plain words
- Hint, Undo, Clear, clash counter with plain-word reasons
  ("same row" / "same column" / "same colour bed" / "touching")
- Gold crowns for queens whose row, column and bed are complete
- Progress (stars, unlocks, settings) is saved on the device

## Build

Pushing to `main` runs the GitHub Actions workflow, which exports a
debug-signed test APK and uploads it as a build artifact.
Local export (Godot 4.3):

```
godot --headless --import
godot --headless --export-release "Android" build/garden-queens.apk
```

(The `DEBUG_KEYSTORE_PATH` placeholder in `export_presets.cfg` is
patched to a real debug keystore path by the workflow, the same way
as the local export script does.)

## Tests

```
godot --headless --path . -s res://tests/check_garden.gd
godot --headless --path . -s res://tests/smoke_scene.gd
```
