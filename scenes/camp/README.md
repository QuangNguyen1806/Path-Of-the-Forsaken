# Camp Scene

Create `CampScene.tscn` in this folder using the Godot editor.

## Required scene tree

```
CampScene        (Node2D)      <- attach scripts/camp/CampScene.gd
├── Intermission (TextureRect) <- YOUR camp background art
│     Layout: Full Rect | Stretch Mode: Scale | Expand Mode: Ignore Size
│     Set Texture to your bg_camp.png directly in the Inspector
├── SpriteLayer  (Node2D)      <- leave empty; sleeping knight spawns here at runtime
└── UI           (CanvasLayer)
    ├── StatsPanel   (Panel)
    │   ├── EncounterLabel (Label)
    │   ├── HPLabel        (Label)
    │   └── GoldLabel      (Label)
    ├── ReadyButton  (Button)  <- "Ready for Battle"
    └── RestButton   (Button)  <- "Rest (heal 30%)"
```

## Steps
1. Right-click `scenes/camp/` in FileSystem > New Scene
2. Root node: Node2D, rename to CampScene
3. Attach `scripts/camp/CampScene.gd`
4. Add children exactly as above
5. Save as `CampScene.tscn`
