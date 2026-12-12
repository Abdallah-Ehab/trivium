# Trivium

**A 2D game engine and visual-programming environment for mobile, built in Flutter.**

Trivium lets you build and play small 2D games on a phone without writing code. You place game objects, draw and animate them, give them physics, and script their behaviour by snapping logic nodes together, Scratch-style. Then you press play and test it on the spot.

It was our university graduation project (Menofia University, 2025), led by [Abdallah Ehab](https://github.com/Abdallah-Ehab).

---

## Features

### Game editor
- Place entities in a scene and set their position, rotation, scale, layer and flip.
- **Rigid-body physics:** velocity, mass, gravity and friction, plus collider components and collision detection.
- Camera, an on-screen joystick and UI elements (buttons, text) for player input.
- Spawn and destroy entities at runtime.
- **Play mode:** a real-time game loop you can start and stop from the editor.

### Visual scripting (node editor)
Programs are built from **37 node types** that snap together into a tree:

| Category | Nodes |
|---|---|
| Flow control | if / else, while, condition groups, logical operators |
| Math | add, subtract, multiply, divide |
| Variables & lists | declare, get, set, increment, decrement, declare list, add to list |
| Movement | move, move for, move towards, teleport, rotate, scale, flip, apply force |
| Physics | collision detection |
| Spawning | spawn, spawn at position, destroy |
| Time | wait for |
| Properties | get property of an entity |

### Animation editor
- Frame-by-frame animation with brushes of different sizes.
- Tweening between frames.
- Multiple animation tracks per entity.

### Also
- Sound component for game audio.
- Accounts, plus project save/load to the cloud with Supabase.

---

## Architecture

```mermaid
flowchart LR
    Ticker["Game loop<br/>(Flutter Ticker, delta time)"] --> EM[EntityManager]
    EM --> E1[Entity]
    EM --> E2[Entity]
    E1 --> C1[RigidBodyComponent]
    E1 --> C2[ColliderComponent]
    E1 --> C3[AnimationControllerComponent]
    E1 --> C4[NodeComponent]
    E1 --> C5[SoundControllerComponent]
    C4 --> N["Node tree<br/>(NodeModel.execute)"]
```

On every frame, the game loop passes the elapsed time to the `EntityManager`. The manager updates each `Entity`, and each entity updates its components in a fixed order: colliders, then physics, then everything else. A `NodeComponent` holds the entity's script, a tree of nodes that an interpreter walks by calling `execute()` on each one.

### Object-oriented design
The engine is built around a small set of abstract base classes and polymorphism:

| Base class | What extends it |
|---|---|
| `Entity` | game objects in the scene |
| `Component` | rigid body, collider, animation, sound, scripting… |
| `NodeModel` | all 37 node types, through `InputNode`, `OutputNode`, `InputOutputNode`, `MultipleInputNode`, `LogicElementNode`… |
| `UIElement` | buttons, text, joystick |
| `ConnectionPointModel` | the snap points between nodes |

Patterns used:
- **Component pattern:** an `Entity` holds typed components (`getComponent<T>()`) instead of using a deep inheritance tree for behaviour.
- **Composite:** node trees (parent/child) and entity hierarchies.
- **Interpreter:** each node implements `execute()` and returns a typed `Result` (success or an error message) instead of throwing.
- **Factory:** `NodeModel.fromJson` and `Component.fromJson` choose the right subclass when a saved project is loaded.
- **Prototype:** `copy()` / `copyWith()` to duplicate entities and nodes.
- **Observer:** models extend `ChangeNotifier`, so the editor UI rebuilds when the game state changes.
- **Mixins as capabilities:** `HasInput`, `HasOutput` and `HasValue` describe what a node can connect to.

State management uses `flutter_bloc` and `provider`.

---

## Project structure

```
lib/
├── entity/              Entity base class, EntityManager
├── component/           Component base class
├── physics_feature/     RigidBody and Collider components
├── node_feature/        visual scripting: NodeModel and all node types
├── block_feature/       block-based scripting UI
├── animation_editor/    frame drawing, tweening, tracks
├── animation_feature/   animation playback component
├── game_scene/          scene view and full-screen game loop
├── camera_feature/      camera
├── sound_feature/       sound component
├── ui_element/          in-game UI: buttons, text, joystick
├── save_load_project_feature.dart
├── login_and_signup/    Supabase auth
└── core/                shared helpers, Result type
```

---

## Running it

You need Flutter 3.x. It runs on Android, iOS and Linux desktop.

**Offline (no account needed):**
```bash
flutter pub get
flutter run            # or: flutter run -d linux
```
Without Supabase keys, Trivium starts in **offline mode**. There's no login, and projects are saved on the device.

**With cloud accounts and sync (Supabase):** pass your project's URL and anon key as build flags:
```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
            --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
```
The app expects a storage bucket named `userstorage`.

---

## Status

Trivium is a graduation project. The core editor, physics, scripting and animation work. **Pose detection**, meant to let game makers move objects with body poses through the phone camera, is experimental and turned off in the code.

## Team
- [Abdallah Ehab](https://github.com/Abdallah-Ehab): team lead
- [eddypencil](https://github.com/eddypencil)
- [OmarEhab14](https://github.com/OmarEhab14)
- [saifaldenmontaser909](https://github.com/saifaldenmontaser909)
- Eyad Sameh

## License
See [LICENSE](LICENSE): viewing and evaluation only, no redistribution.
