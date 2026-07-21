# Scene tree guidance

## Planned application root

```text
App
├── AppStateHost
├── AudioRoot
├── ScreenLayer
│   └── CurrentScreen
└── OverlayLayer
    ├── PauseOverlay
    └── TransitionOverlay
```

## Planned run scene

```text
RunScreen (Node3D)
├── WorldEnvironment
├── DirectionalLight3D
├── CameraRig (Node3D)
│   └── Camera3D (orthographic)
├── WorldRoot (Node3D)
│   ├── RouteRoot
│   ├── EnvironmentRoot
│   ├── EntityRoot
│   │   ├── CaravanView
│   │   └── ThreatViews
│   ├── SignalFxRoot
│   └── EffectsRoot
├── RunController
├── InputController
├── CameraController
└── CanvasLayer
    ├── RunHud
    ├── SignalPalette
    ├── SignalPreview
    └── AccessibilityIndicators
```

## Rules

- The scene tree is presentation and orchestration, not the source of simulation truth.
- `RunController` advances a `RunSimulation` and emits immutable snapshots or events to views.
- Entity views use stable simulation IDs; node instance IDs are not content IDs.
- `InputController` maps touch to commands and cannot directly move the caravan or threats.
- Removing a visual effect node must not change a run result.
- Reusable scene APIs are documented through typed methods and signals.
- The gameplay camera remains orthographic and fixed in orientation; `CameraController` may adapt framing to the viewport but cannot introduce perspective or player-controlled rotation.
- The 3D world is presentation only. The 2D `CanvasLayer` owns touch controls and accessible feedback without becoming simulation truth.
