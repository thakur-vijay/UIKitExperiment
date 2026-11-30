# Phase 1 - UIKit Fundamentals

# 9. UIScene and UIWindowScene

## 1. What Is UIScene?

`UIScene` represents one instance of an app's user interface.

In simple English:

> A scene is a separate copy of the app's UI state. A window scene is the kind of scene that owns one or more screens of UIKit interface.

Before scene-based lifecycle management, iOS generally gave an app one process and one UI lifecycle. Modern iOS applications can manage multiple UI environments for the same app process. iPadOS is the most visible example, because it can show multiple windows from the same application.

`UIScene` is the base object for a scene. UIKit defines specialized scene types:

```text
UIScene
└── UIWindowScene
    └── UIWindow
        └── UIViewController
```

For normal UIKit applications, `UIWindowScene` is the scene type used to present a window.

A scene solves four problems:

1. It separates UI lifecycle state from process lifecycle state.
2. It allows iPad to show multiple windows from the same app.
3. It gives UIKit one lifecycle owner for each UI instance.
4. It gives the app a unit that can be saved, restored, suspended, connected, or disconnected independently.

The scene does not replace `UIApplication`. It represents a UI instance managed inside the application process.

## 2. Why UIWindowScene Exists

`UIWindowScene` exists because a window needs to be associated with a physical or logical screen context.

The scene owns UI-window infrastructure, including:

- The windows created for that scene.
- Screen traits such as size and scale.
- Interface idiom and trait collection changes.
- Activation and lifecycle state.
- Window presentation coordination.
- Multi-window activation support.

The system creates the window scene. The app creates a `UIWindow` for that scene.

The window must be initialized with the scene:

```swift
guard let windowScene = scene as? UIWindowScene else { return }

let window = UIWindow(windowScene: windowScene)
window.rootViewController = rootViewController
window.makeKeyAndVisible()

self.window = window
```

The important relationship is:

```text
UIScene
  |
  v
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
```

Do not create a window like this in a modern scene-based app:

```swift
// Do not use an arbitrary scene-less initialization for the normal launch flow.
let window = UIWindow(frame: UIScreen.main.bounds)
```

That approach does not correctly establish the window's owning window scene. The normal approach is `UIWindow(windowScene:)`.

## 3. Important Terminology

### UIScene

`UIScene` is the base object representing one UI instance.

UIKit may call scene lifecycle methods when the scene:

- Connects.
- Disconnects.
- Moves into the foreground.
- Moves into the background.
- Becomes active.
- Resigns active.

The lifecycle is owned per scene, not only by the entire app.

### UIWindowScene

`UIWindowScene` is a scene that can contain application windows.

It is passed to `SceneDelegate.scene(_:willConnectTo:options:)` as a general `UIScene`. The scene delegate validates and casts it:

```swift
guard let windowScene = scene as? UIWindowScene else { return }
```

This cast is necessary because `UIScene` is the general base type and `UIWindowScene` is only one specialized type.

### UIWindow

`UIWindow` presents a view controller hierarchy on the screen.

Each window belongs to a scene:

```swift
let window = UIWindow(windowScene: windowScene)
```

The window is not a view controller. It is the container that owns the view controller hierarchy and makes the interface visible.

### SceneDelegate

`SceneDelegate` implements scene lifecycle callbacks for one scene.

In this project:

```swift
class SceneDelegate: UIResponder, UIWindowSceneDelegate
```

Each connected scene can have a scene delegate instance.

The scene delegate owns the scene's `window` property:

```swift
var window: UIWindow?
```

### UISceneSession

A `UISceneSession` identifies and manages the scene's session.

It contains information such as:

- The scene role.
- The scene configuration name.
- State restoration identifiers.
- Session-specific identity.

A new session can represent a new iPad window.

A restored session can represent a window that UIKit is reconnecting after relaunch or restoration.

### UISceneConfiguration

`UISceneConfiguration` describes how UIKit should create a scene.

The application delegate provides one when creating or restoring a scene:

```swift
return UISceneConfiguration(
    name: "Default Configuration",
    sessionRole: connectingSceneSession.role
)
```

The configuration is usually defined in `Info.plist` under the scene manifest.

### Activation State

A scene's activation state describes whether it is currently active, inactive, foreground, or background.

The most important values are:

| Activation state | Meaning |
|---|---|
| `.unattached` | The scene is not currently attached to an active lifecycle |
| `.foregroundActive` | The scene is visible and receiving user interaction |
| `.foregroundInactive` | The scene is visible but is not currently receiving interaction |
| `.background` | The scene is no longer in the foreground |

Scene lifecycle methods provide notifications for transitions between these states.

## 4. UIScene Versus UIWindowScene

| Object | Responsibility |
|---|---|
| `UIScene` | Base scene object representing one UI instance |
| `UIWindowScene` | Scene specialized for hosting application windows |
| `UIWindowSceneDelegate` | Delegate protocol for a window scene |
| `SceneDelegate` | The class receiving callbacks for one window scene |
| `UIWindow` | Container that presents a view controller hierarchy |
| `UIViewController` | Manages a screen or section of the scene |

Use `UIScene` when the API explicitly deals with any scene.

Use `UIWindowScene` when the API needs a scene that provides app windows.

Use `SceneDelegate` to connect that window scene to the application's interface.

## 5. Conceptual Lifecycle

### Normal Application Launch

The modern launch sequence is:

```text
Operating system starts the app process
          |
          v
@main creates AppDelegate
          |
          v
UIApplicationDelegate callbacks run
          |
          v
UIKit creates or restores a UISceneSession
          |
          v
AppDelegate returns a UISceneConfiguration
          |
          v
UIKit creates SceneDelegate
          |
          v
It creates a UIWindowScene
          |
          v
SceneDelegate creates UIWindow
          |
          v
The window receives a root view controller
          |
          v
window.makeKeyAndVisible()
          |
          v
sceneDidBecomeActive(_:)
```

The scene lifecycle is independent for every scene.

### Lifecycle Method Meanings

`SceneDelegate` provides the callbacks:

```swift
func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
) {
    // Create and configure the scene's window.
}
```

This is where the app normally creates the window and assigns the root view controller.

```swift
func sceneDidDisconnect(_ scene: UIScene) {
    // Clean up resources that belong only to this scene.
}
```

A disconnected scene may be recreated later. Do not rely on this callback to mean that the process is terminating.

```swift
func sceneDidBecomeActive(_ scene: UIScene) {
    // Restart UI work that was paused.
}
```

This callback means the scene is foreground-active and can accept user interaction.

```swift
func sceneWillResignActive(_ scene: UIScene) {
    // Prepare for a temporary interruption.
}
```

The scene is moving out of active state. For example, Control Center or Notification Center may temporarily cover it.

```swift
func sceneWillEnterForeground(_ scene: UIScene) {
    // Prepare UI and state for the foreground.
}
```

```swift
func sceneDidEnterBackground(_ scene: UIScene) {
    // Save scene state and stop work that does not belong in the background.
}
```

### Scene Lifecycle Versus App Lifecycle

The app process can be:

- Active
- Inactive
- Suspended
- Terminated

A scene can additionally have UI lifecycle transitions of its own.

Use this division:

| Responsibility | Owner |
|---|---|
| Shared services and process setup | `AppDelegate` |
| Scene configuration and session callbacks | `AppDelegate` |
| Window creation | `SceneDelegate` |
| Root view controller setup | `SceneDelegate` |
| Scene UI state | `SceneDelegate` or scene-owned controllers |
| View presentation behavior | `UIViewController` |

Do not place a window's feature state in `AppDelegate`.

Do not use `AppDelegate` as the owner of every scene's UI lifecycle.

## 6. Practical Implementation

### What We Are Building

We will make the existing scene setup explicit and easier to diagnose:

1. Confirm that the connected scene is a `UIWindowScene`.
2. Create a scene-owned `UIWindow`.
3. Assign an existing `UIViewController` as the root.
4. Preserve the window strongly by assigning it to `SceneDelegate.window`.
5. Make the window key and visible.
6. Print lifecycle transitions only for debugging.

No new feature folders are required. This topic changes scene infrastructure, not the MVC structure of an individual screen.

### Existing File Locations

Only the following existing project files are relevant:

```text
UIKitExperiment/
├── AppDelegate.swift
├── SceneDelegate.swift
└── Info.plist
```

The topic implementation is already partially present in `SceneDelegate.swift`.

### Proposed Folder Structure

No new Swift files are required for this topic:

```text
UIKitExperiment/
├── AppDelegate.swift
├── SceneDelegate.swift
└── Info.plist
```

The existing topic folders continue to hold topic-specific screens. `SceneDelegate` is not replaced with a view controller and should not contain the implementation of every topic.

### Implementation 1: Configure the Scene in `SceneDelegate`

Keep the scene connection code small and scene-focused:

```swift
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = ResponderHierarchyViewController()

        self.window = window
        window.makeKeyAndVisible()
    }
}
```

The complete implementation in this project should preserve the normal `SceneDelegate` lifecycle callbacks.

### Why `self.window` Must Be Assigned

This assignment is required:

```swift
self.window = window
```

Without a strong reference, the window may be released if no other owner retains it.

Scene delegates are long-lived scene coordinators. Keeping the window property in the scene delegate gives the scene a stable owner.

Do not write:

```swift
let window = UIWindow(windowScene: windowScene)
window.makeKeyAndVisible()
```

and forget to retain it. `window.makeKeyAndVisible()` does not replace a strong ownership requirement.

### Implementation 2: Verify the Scene Manifest

In `Info.plist`, the scene manifest declares how UIKit creates the window scene:

```xml
<key>UIApplicationSceneManifest</key>
<dict>
    <key>UIApplicationSupportsMultipleScenes</key>
    <false/>
    <key>UISceneConfigurations</key>
    <dict>
        <key>UIWindowSceneSessionRoleApplication</key>
        <array>
            <dict>
                <key>UISceneConfigurationName</key>
                <string>Default Configuration</string>
                <key>UISceneDelegateClassName</key>
                <string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
            </dict>
        </array>
    </dict>
</dict>
```

The two most important entries are:

- `UIApplicationSupportsMultipleScenes`: permits or disables multiple connected scenes.
- `UISceneDelegateClassName`: names the class UIKit instantiates for window scene callbacks.

For this project, `UIApplicationSupportsMultipleScenes` is `false`, so the app is configured for one UI window by default.

This setting does not remove the scene architecture. It only prevents the app from declaring support for users creating additional scenes.

### Implementation 3: Keep Scene Configuration in `AppDelegate`

The existing `AppDelegate` should continue returning the configuration for a connecting session:

```swift
func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
) -> UISceneConfiguration {
    return UISceneConfiguration(
        name: "Default Configuration",
        sessionRole: connectingSceneSession.role
    )
}
```

This callback chooses how a new scene should be created.

Do not create a window in this method. The callback is application-level scene configuration, while window creation belongs in `SceneDelegate`.

## 7. Complete `SceneDelegate` Pattern

A complete scene delegate can include lifecycle logging for the phase demonstration:

```swift
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            print("Scene is not a UIWindowScene")
            return
        }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = ResponderHierarchyViewController()

        self.window = window
        window.makeKeyAndVisible()

        print("Scene connected")
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        print("Scene disconnected")
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        print("Scene became active")
    }

    func sceneWillResignActive(_ scene: UIScene) {
        print("Scene will resign active")
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        print("Scene will enter foreground")
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        print("Scene entered background")
    }
}
```

In production code, lifecycle logging should use `os.Logger` or the project's established logging framework. `print` is suitable only as a simple learning trace.

## 8. How the Files Communicate

```text
AppDelegate
    |
    | returns UISceneConfiguration
    v
UISceneSession
    |
    | creates
    v
UIWindowScene
    |
    | passed to
    v
SceneDelegate
    |
    | creates
    v
UIWindow
    |
    | displays
    v
ResponderHierarchyViewController
    |
    | manages
    v
ResponderHierarchyView
```

The communication is one-way for setup:

1. `AppDelegate` participates in scene-session configuration.
2. UIKit creates the scene and scene delegate.
3. `SceneDelegate` receives the `UIWindowScene`.
4. `SceneDelegate` creates the window and assigns a root view controller.
5. The root view controller creates and manages its view hierarchy.

Scene lifecycle callbacks continue to notify the scene delegate while the scene is connected.

## 9. MainViewController Integration

This project does not currently show a separate `MainViewController` entry point in the referenced scene setup.

The existing integration point is:

```swift
window.rootViewController = ResponderHierarchyViewController()
```

`ResponderHierarchyViewController` is acting as the root view controller for the scene.

For a future topic using `MainViewController`, keep the scene integration minimal:

```swift
window.rootViewController = UINavigationController(
    rootViewController: MainViewController()
)
```

Do not move scene lifecycle logic into `MainViewController`.

The scene delegate should create the window.

The root view controller should manage the topic screen.

## 10. Application Launch Execution Flow

When the app launches:

1. UIKit initializes `AppDelegate` because it is marked with `@main`.
2. `didFinishLaunchingWithOptions` runs for process setup.
3. UIKit reads `UIApplicationSceneManifest`.
4. UIKit creates or restores a `UISceneSession`.
5. `AppDelegate.application(_:configurationForConnecting:options:)` supplies a configuration.
6. UIKit creates a `SceneDelegate`.
7. UIKit creates the `UIWindowScene`.
8. `scene(_:willConnectTo:options:)` runs.
9. `SceneDelegate` creates `UIWindow`.
10. The window receives `ResponderHierarchyViewController` as root.
11. `makeKeyAndVisible()` presents the window.
12. The scene becomes active and can receive interaction.

The launch callback does not create the visible window. Scene connection creates the visible window.

## 11. Execution and Testing

### Run the Application

1. Open `UIKitExperiment.xcodeproj`.
2. Select an iPhone simulator or a physical iPhone.
3. Build and run.
4. Verify that `ResponderHierarchyViewController` appears.
5. Use Xcode's console to inspect the scene lifecycle print statements.

### Verify State Transitions

Test these transitions:

1. Launch the app.
2. Confirm `"Scene connected"` appears.
3. Confirm `"Scene became active"` appears.
4. Press the simulator's Home button.
5. Confirm `"Scene will resign active"` appears.
6. Confirm `"Scene entered background"` appears.
7. Return to the app.
8. Confirm `"Scene will enter foreground"` appears.
9. Confirm `"Scene became active"` appears.

### Expected Output

The screen should show the existing responder hierarchy interface.

The window lifecycle should remain stable while switching between foreground and background.

The lifecycle messages provide evidence that the scene delegate is connected to the scene, not merely that the root view controller rendered.

## 12. Real-World Usage

### When to Use Multiple Scenes

Multiple scenes are useful for iPad applications that support:

- Dragging multiple windows from document links.
- Opening an independent account or document window.
- Side-by-side presentation of separate app areas.
- Independent scene state such as selected document or editing position.

The app must declare scene support and implement meaningful session state.

Do not enable multiple scenes only because the setting can be switched on. Each scene adds complexity to state, notifications, and data ownership.

### When to Avoid Complex Multi-Scene State

Avoid storing all UI state in a process-wide singleton when an iPhone-only app exposes one main window.

For iPad multi-window support, keep state:

- Scene-owned when it belongs to one window.
- Session-owned when it must survive restoration.
- Process-owned only when it is truly application-wide.

Examples:

| State | Appropriate owner |
|---|---|
| Current document in one window | Scene or scene model |
| Login token shared across windows | Process/service-level state |
| Scroll position in one list | View controller or scene state |
| Open scene session list | UIKit and state restoration |

### Scene State Restoration

UIKit can restore scene sessions after relaunch or system recreation.

Production apps should use stable restoration identifiers and save scene-specific values.

Do not rely on restored object instances. Restore meaningful state:

- Selected document identifier.
- Navigation path.
- Current search text.
- Opened tab or item identifier.

Keep restoration data compact and serializable.

## 13. Common Mistakes

### Creating a New Window in Every Callback

Do not create a second window in scene lifecycle callbacks unless a callback is intentionally creating a separate scene window.

`scene(_:willConnectTo:options:)` is the connection point for one window scene.

Create the window once for that connection.

### Using `UIScreen.main`

`UIScreen.main` can introduce incorrect screen assumptions, especially with external displays and multi-window environments.

Use the `UIWindowScene` supplied in `willConnectTo`.

### Using `AppDelegate` to Manage Every Scene

`AppDelegate` is not a scene state container.

Use `SceneDelegate` for each window scene.

Use application-level services and delegates only for process-wide responsibilities.

### Using an Incorrect Strong Reference

The scene delegate must retain its `window` property.

Do not rely on:

- Local variables after the connection callback.
- A view controller that also owns the window.
- Accidental external references.

### Treating App Lifecycle and Scene Lifecycle as Identifiers

Two scenes can be in different activation states in the same app process.

Do not assume:

- Every scene enters the background at exactly the same time.
- A scene's background transition means the app process is terminating.
- An active scene must be the only visible window.

Handle scene callbacks per scene.

### Creating the Root Controller Too Early

The scene root view controller should be created after the `UIWindowScene` is established.

Create it inside `scene(_:willConnectTo:options:)`, then assign it to the window.

Do not depend on an old window or screen-bound state.

## 14. Memory and Ownership

The object ownership chain is:

```text
UIKit
  |
  v
SceneDelegate
  |
  v
UIWindow
  |
  v
UIViewController
  |
  v
UIView
```

Keep the chain clear:

- UIKit owns and creates the scene infrastructure.
- `SceneDelegate` strongly retains the window.
- The window strongly retains its root view controller.
- The view controller strongly retains its view hierarchy.

Avoid creating retain cycles by making delegate properties weak unless the relationship requires strong ownership.

Closures that escape the scene delegate or view controller should capture values appropriately:

```swift
task = { [weak self] in
    self?.handleTask()
}
```

Only use weak capture when it is correct for the relationship. Do not weaken an owner that must remain alive.

## 15. Scene Sessions and Discarding

`didDiscardSceneSessions(_:)` is called when scene sessions are permanently discarded.

For example:

```swift
func application(
    _ application: UIApplication,
    didDiscardSceneSessions sceneSessions: Set<UISceneSession>
) {
    for session in sceneSessions {
        print("Discarded scene:", session.sessionIdentifier)
    }
}
```

This callback is useful for removing resources associated with sessions that will not return.

Do not place a long-running feature cleanup process here. It is a notification callback.

Do not confuse session discard with window backgrounding. Backgrounding is reversible. Discarding removes a scene session permanently.

## 16. Multiple Windows on iPad

To support user-created scenes, the app must declare multiple scene support and provide a valid activation path.

A minimal conceptual activation code is:

```swift
let activity = NSUserActivity(activityType: "com.example.document")

UIApplication.shared.requestSceneSessionActivation(
    nil,
    userActivity: activity,
    options: nil
) { error in
    print("Scene activation failed:", error)
}
```

This is an advanced example. A real app should:

- Use a stable activity type.
- Include enough state to identify the requested document or destination.
- Configure the scene role correctly.
- Handle activation errors.
- Save restoration state.

Do not enable additional windows just to demonstrate the API if the app has no meaningful independent window state.

## 17. Independent Practice

Make a small direct modification to `SceneDelegate`.

Add a private helper that selects the root view controller:

```swift
private func makeRootViewController() -> UIViewController {
    // Choose one existing view controller for this exercise.
}
```

Then use the helper in `scene(_:willConnectTo:options:)`.

Your expected result:

1. The app should still display one window.
2. The selected view controller should appear as the root.
3. The app should remain foreground and background stable.
4. No window should be created in `AppDelegate`.

Wait for my attempt before I provide the solution.

## 18. Industry Perspective

Professional UIKit applications use scenes as boundaries between UI environments.

A strong implementation will:

- Create windows only in `SceneDelegate`.
- Keep process services in `AppDelegate`.
- Keep feature state in controllers or scene-level coordinators.
- Restore useful scene state, not implementation objects.
- Avoid process-wide assumptions about active, background, and disconnected scenes.
- Use scene lifecycle callbacks for scene-specific work.
- Keep scene setup small enough to test and maintain.

`UIScene` and `UIWindowScene` are foundational UIKit concepts, but they should remain infrastructure. Feature behavior belongs in view controllers, models, services, and scene-specific coordinators.

Relevant interview points:

1. `UIApplicationDelegate` handles application-wide callbacks.
2. `UISceneDelegate` and `UIWindowSceneDelegate` handle scene UI callbacks.
3. `UIWindow` belongs to a `UIWindowScene`.
4. `scene(_:willConnectTo:options:)` creates the window and root view controller.
5. `AppDelegate` is not the owner of the normal visible window.
6. Multi-window apps need scene-owned state and session restoration.

The key engineering model is:

```text
One app process
      |
      ├── UIWindowScene A
      │     └── UIWindow
      ├── UIWindowScene B
      │     └── UIWindow
      └── UIWindowScene C
            └── UIWindow
```

The app process is shared, but the UI windows and their lifecycles can be independent.