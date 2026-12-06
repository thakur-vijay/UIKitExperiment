# Phase 1 - UIKit Fundamentals

# 11. UIWindow

## 1. What Is UIWindow?

`UIWindow` is the container that presents a view controller hierarchy on a device screen.

In simple English:

> A window is the top-level UIKit container between the window scene and the application's view controllers.

UIKit uses a window to solve these problems:

1. It gives a view controller hierarchy a container associated with a physical or logical screen.
2. It identifies the key window that should receive primary keyboard and touch-related input.
3. It provides a base responder for the view hierarchy displayed by the scene.
4. It provides presentation and stacking behavior for the interface.
5. It keeps the interface attached to the correct `UIWindowScene`.

A window is not itself a screen and is not a view controller. It is a specialized `UIView` subclass that acts as the root container for a scene's interface.

The normal hierarchy is:

```text
UIWindowScene
      |
      v
UIWindow
      |
      v
UIViewController
      |
      v
UIView
      |
      v
UIResponder hierarchy
```

The window's main responsibilities are:

- Holding the root view controller.
- Participating in the scene's responder chain.
- Tracking whether it is visible.
- Tracking whether it is the key window.
- Hosting views at a window level.
- Presenting the interface for one scene.

## 2. Why UIKit Provides UIWindow

Without a window, UIKit would have no top-level container responsible for attaching a view controller hierarchy to a `UIWindowScene`.

Before scene-based architecture, many apps used a single screen-sized window initialized with `UIScreen.main.bounds`. Modern apps must instead create a window for the specific `UIWindowScene` that UIKit connected:

```swift
let window = UIWindow(windowScene: windowScene)
```

This matters because modern iOS can provide:

- One window in a standard iPhone app.
- Multiple windows for the same app on iPad.
- External displays.
- Window scenes with separate trait collections and safe areas.
- Separate scene lifecycles for independent app interfaces.

Using `UIScreen.main.bounds` can incorrectly assume that there is only one screen and does not correctly associate the window with the window scene.

## 3. Important Terminology

### Root View Controller

The root view controller is the first view controller in the window's view controller hierarchy:

```swift
window.rootViewController = viewController
```

UIKit makes this controller's view the primary content view of the window.

A window should normally have one root view controller. If the interface needs navigation, tabs, sidebars, or split views, those containers can become the root:

```text
UIWindow
  |
  v
UINavigationController
  |
  v
UIViewController
```

Do not replace this hierarchy casually in production. If the app's root interface genuinely changes, update the root intentionally and manage state transitions explicitly.

### Key Window

A key window is the window that receives main keyboard and non-touch events for its scene.

Check it with:

```swift
window.isKeyWindow
```

When `makeKeyAndVisible()` is called, UIKit makes the window key and sets its visibility appropriately.

Do not assume that every visible window is key. Visible and key are related but separate states.

### Window Level

`windowLevel` controls the window's stacking position relative to other application windows.

Standard UIKit levels include:

| Level | Typical use |
|---|---|
| `.normal` | The application's normal interface |
| `.alert` | An alert or alert-like system interface |
| `.statusBar` | Legacy status-bar presentation |

For normal application interfaces, use `.normal` and do not raise the window level without a specific product requirement.

### Window Scene

`UIWindowScene` is the scene that owns application windows.

The scene provides:

- The physical or logical screen context.
- Trait collection updates.
- Safe-area and coordinate-space information.
- Window scene activation state.
- Scene lifecycle callbacks.
- Support for separate app windows on iPad.

The window is scene-owned and must be initialized with the scene:

```swift
let window = UIWindow(windowScene: windowScene)
```

### Key and Visible

`makeKeyAndVisible()` is the normal convenience operation that:

1. Makes the window visible.
2. Makes it key for its window scene.
3. Adds it to the scene's active window presentation.

The window can be visible without being key, but the main application window normally should eventually be both key and visible.

## 4. UIWindow Versus UIViewController and UIWindowScene

| Type | Responsibility |
|---|---|
| `UIWindowScene` | Manages the UI scene and its display context |
| `UIWindow` | Hosts and presents a view controller hierarchy |
| `UIViewController` | Owns screen behavior and controller lifecycle |
| `UIView` | Draws and lays out visual content |
| `UIResponder` | Receives touch and system events |

These classes have different jobs. A window should not contain application business logic, and a view controller should not create and manage a second scene-owned window unless that behavior is intentional.

Conceptually:

```text
SceneDelegate
  |
  | creates and owns
  v
UIWindow
  |
  | presents
  v
UIViewController
  |
  | owns
  v
UIView
```

## 5. Conceptual Window Lifecycle

### Application Launch

```text
Operating system starts the app process
          |
          v
AppDelegate performs application setup
          |
          v
UIKit creates or restores a UIWindowScene
          |
          v
SceneDelegate.scene(_:willConnectTo:options:) runs
          |
          v
SceneDelegate validates the UIWindowScene
          |
          v
SceneDelegate creates UIWindow
          |
          v
SceneDelegate creates and assigns rootViewController
          |
          v
SceneDelegate assigns window to its strong property
          |
          v
makeKeyAndVisible() presents the hierarchy
          |
          v
The root controller runs viewDidLoad/viewWillAppear/viewDidAppear
```

The window must remain strongly retained. In this project, `SceneDelegate.window` provides that ownership:

```swift
var window: UIWindow?
```

Do not create a local window and lose the reference after `scene(_:willConnectTo:options:)` returns.

## 6. Practical Implementation

### What We Are Building

We will create a dedicated UIWindow demonstration:

1. Create a scene-owned `UIWindow`.
2. Assign a dedicated demonstration view controller as its root.
3. Display whether the window is key.
4. Display the window level.
5. Provide a refresh action that reads the window state.
6. Keep all UIWindow-related controller and view code inside the topic folder.

The existing launch flow can test the topic without modifying `MainViewController`.

### Proposed Folder Structure

```text
UIKitExperiment/
├── SceneDelegate.swift
├── ViewController.swift
└── 01_Phase/
    └── 11_UIWindow/
        ├── UIWindow.md
        ├── Controllers/
        │   └── UIWindowDemoViewController.swift
        └── Views/
            └── UIWindowDemoView.swift
```

### Files to Create

Create these two Swift files inside the existing topic folder:

| File | Responsibility |
|---|---|
| `Controllers/UIWindowDemoViewController.swift` | Creates the dedicated view, handles the refresh action, and reads window state |
| `Views/UIWindowDemoView.swift` | Builds and lays out the demonstration interface |

Do not add UIWindow creation logic to `MainViewController` or `ViewController`. The scene delegate owns window creation.

Add both Swift files to the `UIKitExperiment` target in Xcode using:

```text
File -> Add Files to "UIKitExperiment"...
```

Keep the folder reference meaningful, but verify that **Add to targets: UIKitExperiment** is enabled.

## 7. Complete View Implementation

Create `Views/UIWindowDemoView.swift`:

```swift
//
//  UIWindowDemoView.swift
//  UIKitExperiment
//

import UIKit

final class UIWindowDemoView: UIView {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "UIWindow Demo"
        label.font = .preferredFont(forTextStyle: .title1)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let keyStatusLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let levelStatusLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let refreshButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Refresh Window State"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureView()
    }

    func updateWindowState(isKey: Bool, level: UIWindow.Level) {
        keyStatusLabel.text = "Is Key Window: \(isKey)"

        switch level {
        case .normal:
            levelStatusLabel.text = "Window Level: normal"
        case .alert:
            levelStatusLabel.text = "Window Level: alert"
        default:
            levelStatusLabel.text = "Window Level: custom (\(level.rawValue))"
        }
    }

    private func configureView() {
        backgroundColor = .systemBackground

        addSubview(titleLabel)
        addSubview(keyStatusLabel)
        addSubview(levelStatusLabel)
        addSubview(refreshButton)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: safeAreaLayoutGuide.topAnchor,
                constant: 32
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: layoutMarginsGuide.leadingAnchor
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: layoutMarginsGuide.trailingAnchor
            ),

            keyStatusLabel.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 32
            ),
            keyStatusLabel.leadingAnchor.constraint(
                equalTo: layoutMarginsGuide.leadingAnchor
            ),
            keyStatusLabel.trailingAnchor.constraint(
                equalTo: layoutMarginsGuide.trailingAnchor
            ),

            levelStatusLabel.topAnchor.constraint(
                equalTo: keyStatusLabel.bottomAnchor,
                constant: 16
            ),
            levelStatusLabel.leadingAnchor.constraint(
                equalTo: layoutMarginsGuide.leadingAnchor
            ),
            levelStatusLabel.trailingAnchor.constraint(
                equalTo: layoutMarginsGuide.trailingAnchor
            ),

            refreshButton.topAnchor.constraint(
                equalTo: levelStatusLabel.bottomAnchor,
                constant: 32
            ),
            refreshButton.centerXAnchor.constraint(equalTo: centerXAnchor)
        ])
    }
}
```

The view does not decide which UIKit window owns it. It receives window state from the view controller.

## 8. Complete Controller Implementation

Create `Controllers/UIWindowDemoViewController.swift`:

```swift
//
//  UIWindowDemoViewController.swift
//  UIKitExperiment
//

import UIKit

final class UIWindowDemoViewController: UIViewController {

    private let demoView = UIWindowDemoView()

    override func loadView() {
        view = demoView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIWindow"

        demoView.refreshButton.addTarget(
            self,
            action: #selector(refreshWindowState),
            for: .touchUpInside
        )

        refreshWindowState()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        refreshWindowState()
    }

    @objc private func refreshWindowState() {
        guard let window = view.window else {
            demoView.updateWindowState(isKey: false, level: .normal)
            return
        }

        demoView.updateWindowState(
            isKey: window.isKeyWindow,
            level: window.windowLevel
        )
    }
}
```

Important implementation details:

- `loadView()` assigns the custom view before `viewDidLoad()`.
- `viewDidLoad()` configures the button target and performs the first state update.
- `viewDidAppear(_:)` repeats the update after the view is attached to the window.
- `view.window` is preferred over a directly stored window when the view controller only needs to inspect its own presentation context.
- The controller does not create or replace the window. `SceneDelegate` owns that responsibility.
- `refreshWindowState()` uses an Objective-C action because `UIButton` uses the target-action API.

## 9. Complete SceneDelegate Integration

Modify `SceneDelegate.swift` as follows:

```swift
//
//  SceneDelegate.swift
//  UIKitExperiment
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            assertionFailure("Expected a UIWindowScene")
            return
        }

        let rootViewController = UIWindowDemoViewController()
        let window = UIWindow(windowScene: windowScene)

        window.windowLevel = .normal
        window.rootViewController = rootViewController

        self.window = window
        window.makeKeyAndVisible()
    }
}
```

The old launch examples can be replaced with this line:

```swift
let rootViewController = UIWindowDemoViewController()
```

The existing `SceneDelegate.sceneDidDisconnect(_:)` and related lifecycle methods can remain if your project already uses them.

### Important Code Sections

#### Scene Validation

```swift
guard let windowScene = scene as? UIWindowScene else {
    assertionFailure("Expected a UIWindowScene")
    return
}
```

`scene` is typed as `UIScene`, so the code verifies and converts it to `UIWindowScene`.

Do not force this cast:

```swift
let windowScene = scene as! UIWindowScene
```

An unexpected scene type should be handled safely.

#### Window Creation

```swift
let window = UIWindow(windowScene: windowScene)
```

This initializer ties the window to the scene. It is the modern replacement for a frame-only launch window.

#### Root Assignment

```swift
window.rootViewController = rootViewController
```

The root view controller owns the first application screen. Replacing the root later should be a deliberate state transition, not an accidental recreation of the UI.

#### Strong Retention

```swift
window.rootViewController = rootViewController
self.window = window
```

The scene delegate must retain the window through `self.window`. The root view controller may be retained by the window, while the scene delegate retains the complete window.

#### Making It Key and Visible

```swift
window.makeKeyAndVisible()
```

This completes the launch presentation of the window. It makes the window visible and key for the main interaction flow.

## 10. MainViewController Integration

This topic does not require integration through `MainViewController`.

The launch flow is controlled by `SceneDelegate`, so `UIWindowDemoViewController` becomes the window's root view controller directly:

```text
SceneDelegate
  |
  v
UIWindow
  |
  v
UIWindowDemoViewController
```

The existing `ViewController.swift` is not the launch root in this project. If it is introduced later as a menu or topic switcher, it can present this implementation as a child or push it into navigation:

```swift
let windowDemoViewController = UIWindowDemoViewController()
navigationController?.pushViewController(windowDemoViewController, animated: true)
```

That navigation code should remain in the existing menu controller. It should not recreate or replace the application's UIWindow.

## 11. Execution Flow

### 1. Application Launch

`AppDelegate` starts the application process and supplies scene configuration. UIKit creates or restores `UIWindowScene`.

### 2. Scene Connection

UIKit calls `SceneDelegate.scene(_:willConnectTo:options:)`.

### 3. Scene Validation

`SceneDelegate` casts `UIScene` to `UIWindowScene`.

### 4. Window Creation

`SceneDelegate` creates:

```swift
let window = UIWindow(windowScene: windowScene)
```

### 5. Root Assignment

The dedicated demo controller becomes the root view controller.

### 6. Window Ownership

The scene delegate stores the window in `self.window`.

### 7. Presentation

`makeKeyAndVisible()` presents the window and controller.

### 8. Controller and View Lifecycle

The demo controller loads its view and updates the key-window status:

```text
loadView
  |
  v
viewDidLoad
  |
  v
viewWillAppear
  |
  v
viewDidAppear
```

`viewDidAppear(_:)` is the reliable location for a first refresh because the window has already completed attachment.

### 9. User Interaction

When the refresh button is tapped:

```text
UIButton sends .touchUpInside
  |
  v
refreshWindowState()
  |
  v
view.window
  |
  v
isKeyWindow and windowLevel
  |
  v
demoView.updateWindowState(...)
```

## 12. How to Run and Verify

1. Create `UIWindowDemoView.swift` in `Views/`.
2. Create `UIWindowDemoViewController.swift` in `Controllers/`.
3. Add both files to the `UIKitExperiment` target.
4. Replace the launch root line in `SceneDelegate.swift` with `UIWindowDemoViewController()`.
5. Build and run on an iPhone simulator.
6. Confirm that:
   - The title says `UIWindow Demo`.
   - `Is Key Window: true` is displayed.
   - `Window Level: normal` is displayed.
   - The refresh button works.

If the window status remains false, inspect:

- Whether `makeKeyAndVisible()` was called.
- Whether another window became key.
- Whether a presentation or scene transition occurred after `viewDidAppear(_:)`.
- Whether `SceneDelegate` actually created the current scene's window.

## 13. Expected Output

The app should launch directly into the UIWindow demo.

The interface should contain:

- A centered title: `UIWindow Demo`.
- A key-window status label.
- A window-level status label.
- A filled refresh button.

After launch, the demo should report:

```text
Is Key Window: true
Window Level: normal
```

Tapping **Refresh Window State** should recalculate and redisplay the window state.

## 14. Why This Implementation Is Correct

This implementation keeps responsibilities separated:

| Component | Responsibility |
|---|---|
| `SceneDelegate` | Creates and retains the scene-owned window |
| `UIWindowDemoViewController` | Reads window state and handles interactions |
| `UIWindowDemoView` | Builds and lays out labels and the button |
| `UIWindow` | Presents the root controller and owns the interface container |

The implementation does not read `UIScreen.main.bounds`, create a window with an arbitrary frame, or place window management inside a child view controller.

## 15. Common Mistakes

### 1. Creating a Window with UIScreen.main.bounds

Incorrect in modern scene-based applications:

```swift
let window = UIWindow(frame: UIScreen.main.bounds)
```

This does not explicitly associate the window with the current `UIWindowScene`.

Use:

```swift
let window = UIWindow(windowScene: windowScene)
```

### 2. Losing the Window Reference

This only creates a local window:

```swift
let window = UIWindow(windowScene: windowScene)
window.makeKeyAndVisible()
```

It may be accepted by a scene temporarily, but the scene delegate should retain the window explicitly:

```swift
self.window = window
```

### 3. Confusing Visible with Key

A window can be visible but not key.

Use `window.isHidden` for visibility when needed and `window.isKeyWindow` for key-window state. Avoid assuming one property proves the other.

### 4. Placing Window Management in Every View Controller

Only scene infrastructure should decide when and how the main window is created.

View controllers should:

- Manage their own screen behavior.
- Read presentation state when necessary.
- Present or navigate to other controllers.
- Avoid replacing the application window unnecessarily.

### 5. Replacing the Root Too Casually

Replacing `rootViewController` can discard controller state and cause transition behavior that is difficult to reason about.

Use a real container such as `UINavigationController`, `UITabBarController`, or `UISplitViewController` when it fits the interface. Replace the root only for intentional application state changes such as onboarding completion or login/logout.

### 6. Raising the Window Level Unnecessarily

Setting a custom window level can place interface content above normal app UI.

For ordinary screens:

```swift
window.windowLevel = .normal
```

Use higher levels only for valid presentation requirements and clean them up when no longer needed.

### 7. Creating More Windows Than the Product Requires

Most apps should have one app window per active scene. Additional windows introduce:

- Input ambiguity.
- Stacking mistakes.
- Scene ownership complexity.
- Unexpected key-window transitions.
- Additional safe-area and external-display concerns.

Use an additional window only when an actual requirement warrants it.

## 16. Industry Perspective

### Real-World Use Cases

Production applications use UIWindow for:

- Creating the primary interface for each scene.
- Swapping the root interface during authentication or onboarding.
- Supporting iPad multi-window behavior.
- Creating temporary pop-over or alert-like presentation infrastructure.
- Presenting interfaces on an external display.

In standard iPhone applications, `UIWindow` is usually created once and kept for the lifetime of the scene.

### Authentication and App State

A root controller switch is common for:

```text
Logged out -> UINavigationController(Login)
Logged in  -> UINavigationController(Main)
```

When switching the root, explicitly cancel or cleanup old scene state before discarding it:

- Stop old timers.
- Cancel unnecessary network work.
- Clear secrets after logout.
- Preserve or restore only state that should survive.

Do not use a window replacement as a substitute for proper view controller lifecycle cleanup.

### Scene and Window Ownership

In a multi-window application:

- Every active scene may own a window.
- Each window scene can have separate UI state.
- A window from one scene must not be moved into another scene.
- `isKeyWindow` is window-scene-sensitive; it does not mean that the window is key relative to every window in the app process.

### Maintainability

Keep these responsibilities in separate components:

```text
SceneDelegate
  - window creation
  - scene root selection
  - scene lifecycle coordination

RootViewController
  - root container behavior

FeatureViewController
  - feature-specific UI behavior

FeatureView
  - layout and visual presentation
```

This separation prevents window infrastructure from leaking throughout the feature codebase.

## 17. Relevant Interview Questions

### 1. What is UIWindow?

`UIWindow` is the top-level container that presents a view controller hierarchy for a window scene.

### 2. How does UIWindow differ from UIView?

`UIView` is a visual view inside a view hierarchy. `UIWindow` is the top-level container that presents and receives context for that hierarchy.

### 3. When is `makeKeyAndVisible()` used?

It is used after assigning the root view controller to make the window visible and key.

### 4. Why is `UIWindow(windowScene:)` preferred?

It associates the window with the exact scene that owns it and avoids assuming a single `UIScreen.main` context.

### 5. What is the difference between key and visible?

A visible window is part of the scene's presented interface. A key window receives primary keyboard and non-touch events.

### 6. Who should create the application's main window?

`SceneDelegate` should create the main window when UIKit connects a `UIWindowScene`.

### 7. Why should the window be retained?

The window must remain strongly owned for the lifetime of its scene. `SceneDelegate.window` normally provides that retention.

### 8. What is the root view controller?

It is the first view controller in the window's view controller hierarchy.

## 18. Independent Practice

Modify `UIWindowDemoViewController` and `UIWindowDemoView` so the interface also displays the window scene's activation state.

Expected result:

- Add a third status label named `Scene State`.
- Read the activation state from `view.window?.windowScene?.activationState`.
- Display one of these values:
  - `unattached`
  - `foregroundInactive`
  - `foregroundActive`
  - `background`
- Refresh the scene state whenever the refresh button is tapped.

Do not add the solution yet. Modify the actual Swift files and verify the result by running the app.