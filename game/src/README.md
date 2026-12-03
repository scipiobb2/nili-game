# game/src

The game's code, in packages named for the game:

- `entities/`: values and things with fields, such as `GridPos` and `GridWorld`
- `logic/`: rules and services over them, such as `MovementService` and `ManualPlay`
- `data/`: level resources and their loaders
- `views/`: scenes, UI, drawing and input

`entities/` and `logic/` are the deterministic core: no `Node`, `SceneTree`, `Input` or
clock. The rules for each package are in `_meta/architecture.md`, Code layout.
