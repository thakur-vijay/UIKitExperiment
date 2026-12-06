# Phase 1 - UIKit Fundamentals

# 10. UISceneDelegate

## 1. What Is UISceneDelegate?

`UISceneDelegate` is the protocol that defines callbacks for one `UIScene` instance.

In simple English:

> `UISceneDelegate` is UIKit's communication contract for the lifecycle and connection state of one UI scene.

For apps that show a window, the more specific protocol is `UIWindowSceneDelegate`. The project's `SceneDelegate` implements both the responder protocol and the window-scene delegate protocol:

```swift
final class SceneDelegate: UIResponder, UIWindowSceneDelegate
```

The word "delegate" does not mean that `SceneDelegate` owns every feature in the application. It owns infrastructure callbacks for one connected window scene.

`UISceneDelegate` solves these problems:

1. Each UI scene needs an independent lifecycle.
2. UIKit needs a place to create the window for a newly connected scene.
3. iPadOS needs to manage separate application windows.
4. Scene-specific UI state needs to be saved and restored independently.
5. UIKit needs to pause, resume, disconnect, or reconnect one scene without pretending the entire app process has changed.

Before scene-based lifecycle management, application launch and UI lifecycle were managed mostly around `UIApplicationDelegate`. Modern iOS still has application-level responsibilities, but UI-window behavior belongs to `SceneDelegate`.

## 2. Why a Scene Delegate Exists

One app process can own one or several UI scenes.

For example, on iPad an app process might have:

- A scene showing a document list.
- A second scene showing a document editor.
- A third scene that is suspended while it is not visible.

Those scenes belong to the same application process but have independent UI lifecycles.

The application delegate can answer application-wide questions:

- Which scene configuration should be used?
- Which process-wide service should start?
- Which scene session was discarded?

The scene delegate answers scene-specific questions:

- Should this scene create a window now?
- Which view controller should be the root?
- What state should be restored for this scene?
- What should happen when this scene enters the background?
- What should happen when this scene becomes active again?

The responsibility split is:

```text
AppDelegate
  |
  | Application-wide responsibilities
  v
UISceneSession / UIScene
  |
  v
SceneDelegate
  |
  | Scene-specific lifecycle
  v
UIWindow
  |
  v
UIViewController
```

A scene delegate is not a replacement for a view controller. It performs scene setup and lifecycle coordination. A view controller continues to own a screen and its interaction behavior.

## 3. Important Terminology

### UIScene

`UIScene` is the base object representing one UI instance managed by UIKit.

An app can receive callbacks for a scene when the scene:

- Connects to the app process.
- Disconnects.
- Moves to the foreground.
- Moves to the background.
- Becomes active.
- Resigns active.

### UIWindowScene

`UIWindowScene` is the specialized scene used by applications that present windows.

`scene(_:willConnectTo:options:)` receives a general `UIScene`. Cast it before creating an interface:

```swift
guard let windowScene = scene as? UIWindowScene else {
    return
}
```

This cast matters because a scene is not guaranteed to support application windows.

### UIWindowSceneDelegate

`UIWindowSceneDelegate` extends scene callback behavior for scenes that own windows.

In this project:

```swift
class SceneDelegate: UIResponder, UIWindowSceneDelegate
```

`SceneDelegate` is an instance dedicated to a connected window scene. Do not assume that one scene delegate instance represents the entire app process.

### UISceneSession

A `UISceneSession` identifies and manages the lifecycle of a scene.

It provides:

- A session identifier.
- A role that describes how UIKit uses the scene.
- Configuration information.
- A unit for scene restoration and discard behavior.

Do not use the session identifier as user data or as a replacement for an application model. It is UIKit's identity for a scene session.

### UIScene.ConnectionOptions

Connection options describe how the scene launched or connected.

Examples include:

- A URL used to open the app.
- A user activity to continue.
- A shortcut action.
- A notification response.
- A connection from an existing scene session.

For the initial implementation, connection options may not be used. The callback should still accept and handle them without assuming they contain a value.

### Activation State

Every scene has an activation state:

| State | Meaning |
|---|---|
| `.unattached` | The scene is not attached to a lifecycle |
| `.foregroundInactive` | It is foreground but temporarily not receiving interaction |
| `.foregroundActive` | It is foreground and receiving interaction |
| `.background` | It is not in the foreground |

The lifecycle callbacks move a scene between these states.

## 4. UISceneDelegate Versus UIApplicationDelegate

These protocols have different scopes.

| Object | Responsibility |
|---|---|
| `UIApplication` | Shared application process object |
| `UIApplicationDelegate` | Process-wide application callbacks |
| `AppDelegate` | Class implementing `UIApplicationDelegate` |
| `UISceneDelegate` | Callbacks for one scene |
| `UIWindowSceneDelegate` | Callbacks for a scene that owns windows |
| `SceneDelegate` | Project class implementing scene callbacks |
| `UIWindow` | Container for one scene's view controller hierarchy |

App-level setup should stay in `AppDelegate`.

Scene setup should stay in `SceneDelegate`.

Screen behavior should stay in view controllers and their views.

## 5. Conceptual Lifecycle

### Normal Launch

```text
Operating system starts the app process
          |
          v
@main creates AppDelegate
          |
          v
didFinishLaunchingWithOptions runs
          |
          v
UIKit reads UIApplicationSceneManifest
          |
          v
UIKit creates or restores a UISceneSession
          |
          v
AppDelegate supplies a UISceneConfiguration
          |
          v
UIKit creates SceneDelegate
          |
          v
UIKit creates UIWindowScene
          |
          v
scene(_:willConnectTo:options:) runs
          |
          v
SceneDelegate creates UIWindow
          |
          v
SceneDelegate assigns the root view controller
          |
          v
UIWindow becomes key and visible
          |
          v
Scene becomes foreground active
```

The window is not created in `AppDelegate`. It is created in `SceneDelegate.scene(_:willConnectTo:options:)`.

### Method Responsibilities

| Method | Responsibility |
|---|---|
| `scene(_:willConnectTo:options:)` | Create and attach the window for a newly connected scene |
| `sceneDidDisconnect(_:)` | Release resources that cannot survive scene reconnect |
| `sceneDidBecomeActive(_:)` | Restart scene work that paused while inactive |
| `sceneWillResignActive(_:)` | Prepare for a temporary interruption |
| `sceneWillEnterForeground(_:)` | Resume before the scene becomes active |
| `sceneDidEnterBackground(_:)` | Save state and suspend expensive work |

## 6. Practical Implementation

### What We Are Building

We will make the existing scene delegate explicit and observable:

1. Validate that UIKit connected a `UIWindowScene`.
2. Create a scene-owned `UIWindow`.
3. Assign one existing view controller as the window root.
4. Keep a strong reference in `SceneDelegate.window`.
5. Make the window key and visible.
6. Add optional lifecycle logging for debugging.

No new Swift files are required.

### Existing File Locations

The relevant files are:

```text
UIKitExperiment/
├── AppDelegate.swift
├── SceneDelegate.swift
└── Info.plist
```

The topic-specific view controller remains in its own folder:

```text
UIKitExperiment/01_Phase/
└── 06_UIResponder and the Responder Hierarchy/
    └── Controllers/
        └── ResponderHierarchyViewController.swift
```

No new topic folders or implementation files are needed for the delegate itself.

### Proposed Folder Structure

Do not create another application entry point for this topic:

```text
UIKitExperiment/
├── AppDelegate.swift
├── SceneDelegate.swift
├── Info.plist
└── 01_Phase/
    └── 10_UISceneDelegate/
        └── UISceneDelegate.md
```

The existing root view controller can remain wherever it belongs. `SceneDelegate` should only choose and present it.

## 7. Complete SceneDelegate Implementation

The existing `SceneDelegate.swift` can be completed as follows:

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

        let rootViewController = ResponderHierarchyViewController()
        let window = UIWindow(windowScene: windowScene)

        window.rootViewController = rootViewController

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

This is a complete learning implementation. It intentionally omits state restoration and URL handling because the current project does not need them.

In production, replace `print` calls with the project's logging system or remove debug logs before release.

### Important Code Sections

#### Cast the Scene

```swift
guard let windowScene = scene as? UIWindowScene else {
    assertionFailure("Expected a UIWindowScene")
    return
}
```

The general `UIScene` parameter is cast to `UIWindowScene` because normal application windows require the window-scene context.

Do not create the window before confirming the cast.

#### Create the Window

```swift
let window = UIWindow(windowScene: windowScene)
```

This initializer is important.

It associates the window with the scene that owns it. It also avoids the incorrect old pattern of constructing a screen-sized window with `UIScreen.main.bounds`.

#### Assign the Root

```swift
window.rootViewController = ResponderHierarchyViewController()
```

The window owns and displays the view controller hierarchy beginning with this root view controller.

The root controller should be created after the scene exists. It should not be created globally as a replacement for scene setup.

#### Retain the Window

```swift
self.window = window
```

The scene delegate must retain the window strongly.

UIKit may create the scene and call the delegate, but the delegate's `window` property gives the interface an explicit owner.

#### Present the Window

```swift
window.makeKeyAndVisible()
```

This makes the window:

- Visible.
- The key window for this scene.
- Ready to receive interaction through its responder hierarchy.

## 8. Scene Manifest Configuration

The scene delegate class name is declared in `Info.plist`:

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

The manifest tells UIKit which scene delegate class handles this scene role.

The module substitution:

```text
$(PRODUCT_MODULE_NAME).SceneDelegate
```

must resolve to the product module that contains `SceneDelegate`.

For the current project, multiple scenes are disabled:

```xml
<key>UIApplicationSupportsMultipleScenes</key>
<false/>
```

This is normally appropriate for a one-window iPhone demonstration. It does not remove the scene lifecycle; iPhone apps still receive scene callbacks.

## 9. AppDelegate Scene Configuration

The application delegate supplies the matching scene configuration:

```swift
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }
}
```

This callback does not create a window.

It tells UIKit which configuration should be used to create the scene. `SceneDelegate` creates the window after UIKit has established the `UIWindowScene`.

The separation is:

```text
AppDelegate: choose a scene configuration
SceneDelegate: create and manage that scene's window
ViewController: manage the screen
```

## 10. How the Components Communicate

```text
AppDelegate
    |
    | returns scene configuration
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
    | retains
    v
ResponderHierarchyViewController
    |
    | creates and manages
    v
ResponderHierarchyView
```

The setup communication is one direction:

1. UIKit creates the scene delegate.
2. UIKit passes the scene to `SceneDelegate`.
3. `SceneDelegate` validates the scene as `UIWindowScene`.
4. `SceneDelegate` creates the window.
5. The window receives a root view controller.
6. The root view controller creates and manages its view hierarchy.

Later interaction does not usually route through `SceneDelegate`. Touches follow the normal responder chain:

```text
UIView
  |
  v
UIViewController
  |
  v
UIWindow
  |
  v
Responder hierarchy
```

The scene delegate should not become a central event bus for normal UI interactions.

## 11. MainViewController Integration

This project does not currently contain a separate `MainViewController` entry point. The existing scene setup uses `ResponderHierarchyViewController` directly as the root.

The current integration is:

```swift
window.rootViewController = ResponderHierarchyViewController()
```

If the project later adds a `MainViewController`, keep scene setup minimal:

```swift
window.rootViewController = MainViewController()
```

For navigation, the integration can become:

```swift
let navigationController = UINavigationController(
    rootViewController: MainViewController()
)

window.rootViewController = navigationController
```

Do not move the entire scene implementation into `MainViewController`.

`SceneDelegate` should:

- Validate the scene.
- Create the window.
- Select the root.
- Present the window.

`MainViewController` or another dedicated controller should:

- Manage the topic UI.
- Handle screen interaction.
- Coordinate with models and child controllers.

## 12. Application Launch Execution Flow

When the app launches:

1. UIKit creates the application and app delegate.
2. `didFinishLaunchingWithOptions` runs.
3. UIKit reads the scene manifest.
4. UIKit creates or restores the scene session.
5. `AppDelegate` returns a scene configuration.
6. UIKit creates `SceneDelegate`.
7. UIKit creates the `UIWindowScene`.
8. `scene(_:willConnectTo:options:)` executes.
9. `SceneDelegate` creates and retains `UIWindow`.
10. The window gets `ResponderHierarchyViewController` as root.
11. `makeKeyAndVisible()` presents the hierarchy.
12. The scene becomes active and receives interaction.

The root view controller's `viewDidLoad()` runs after the window presents its view hierarchy.

Do not run feature setup in `AppDelegate` and then assume `SceneDelegate` has not run. For scene-specific UI, `SceneDelegate` is the owner.

## 13. Execution and Testing

### Run the Application

1. Open `UIKitExperiment.xcodeproj`.
2. Select an iPhone simulator or a physical iPhone.
3. Build and run.
4. Verify that `ResponderHierarchyViewController` appears.
5. Open Xcode's console.
6. Confirm the scene lifecycle messages appear.

### Verify the Scene Connection

When the app starts, look for:

```text
Scene connected
Scene became active
```

If the root interface appears but no `"Scene connected"` message appears, verify that:

- `SceneDelegate` is named correctly in `Info.plist`.
- `$(PRODUCT_MODULE_NAME).SceneDelegate` resolves to this module.
- The scene delegate class has the required protocol conformance.
- The implementation is in the target that is built.

### Verify Lifecycle Transitions

1. Launch the app.
2. Press the simulator's Home button.
3. Confirm `"Scene will resign active"` appears.
4. Confirm `"Scene entered background"` appears.
5. Return to the app.
6. Confirm `"Scene will enter foreground"` appears.
7. Confirm `"Scene became active"` appears.

During a phone call, control-center display, or app switcher interruption, the scene may move to `.foregroundInactive` before becoming active again.

### Expected Output

The app should display the existing responder hierarchy interface.

While switching between foreground and background:

- The window should remain valid.
- A new window should not be created in every lifecycle callback.
- The root view controller should remain connected.
- The lifecycle messages should describe the same scene.

## 14. Scene Lifecycle Deep Dive

### scene(_:willConnectTo:options:)

Use this method to connect the interface to a scene:

```swift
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
```

This callback can run for a newly created scene or a scene that UIKit is reconnecting.

Do not place persistent state in the local `window` variable. Assign it to `self.window` before presentation.

### sceneDidDisconnect(_:)

Use this callback for scene resources that should be released when the scene is disconnected:

```swift
func sceneDidDisconnect(_ scene: UIScene) {
    print("Releasing resources for scene:", scene.session.sessionIdentifier)
}
```

Do not assume every disconnect means the app is terminating.

A scene can disconnect and reconnect, especially during restoration or resource management.

### sceneWillResignActive(_:)

The scene is no longer expected to receive uninterrupted interaction.

Examples:

- A phone call interrupt appears.
- The app switcher brings an inactive state.
- Control Center or Notification Center appears.

Use this callback to pause animations or operations that depend on active interaction.

Do not perform expensive state saving here if `sceneDidEnterBackground(_:)` is a safer and more complete point.

### sceneDidBecomeActive(_:)

The scene is foreground and available for interaction.

Use this callback to:

- Restart timers.
- Resume a paused animation.
- Refresh scene-specific UI.
- Re-register scene notifications if needed.

Do not repeatedly create the window here.

### sceneWillEnterForeground(_:)

The scene is returning from the background before it becomes active.

Use this callback to:

- Prepare scene resources.
- Refresh data that may have changed.
- Prepare animations.

This callback is not guaranteed to be the correct place for every network request. It runs on each foreground transition, so it must not create duplicate work.

### sceneDidEnterBackground(_:)

The scene is no longer visible.

Use this callback to:

- Save scene-specific state.
- Pause timers.
- Stop location updates or animations.
- Release temporary caches.
- Submit non-sensitive background work appropriately.

Do not make assumptions about the app process being terminated. The process can remain alive while scenes are in the background.

## 15. Connection Options

Connection options can identify how UIKit opened a scene.

A URL example is:

```swift
for url in connectionOptions.urlContexts {
    print("Opened URL:", url.url)
}
```

A user activity example is:

```swift
if let activity = connectionOptions.userActivities.first {
    print("Restoring activity:", activity.activityType)
}
```

Connection options should be processed only in a way supported by the app's data model.

For example:

```swift
if let documentURL = connectionOptions.urlContexts.first?.url {
    // Construct scene state using documentURL.
}
```

Do not assume a URL belongs to this app or that its contents are valid. Validate scheme, host, format, and permissions when appropriate.

## 16. State and Ownership

The scene ownership chain is:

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

Keep ownership expectations clear:

- UIKit owns and creates the scene infrastructure.
- `SceneDelegate` retains the window.
- The window retains the root view controller.
- The root view controller retains its view hierarchy.

For scene-specific state, choose an owner that is independent of a particular view instance:

```swift
final class SceneModel {
    var selectedItemIdentifier: String?
}
```

A view controller can retain the scene model, or a scene coordinator can own it.

Avoid storing persistent UI state in static variables unless it is genuinely application-wide.

## 17. Memory Management

Avoid cycles in delegate and closure relationships.

An escaping closure retained by a scene service should capture the scene delegate weakly when the service can outlive the scene:

```swift
sceneService.onUpdate = { [weak self] state in
    self?.render(state)
}
```

Do not weaken every owner automatically. Use weak capture only when the service may retain the closure and the scene delegate does not need to keep that service alive.

The window property should be a strong property:

```swift
var window: UIWindow?
```

This is a stable strong ownership edge. It is not a retain cycle if the scene infrastructure owns the scene delegate and the delegate owns the window.

## 18. Common Mistakes

### Creating a Window in AppDelegate

Do not create `UIWindow` in `application(_:didFinishLaunchingWithOptions:)`.

The application delegate may run before UIKit has supplied the correct `UIWindowScene`.

Use `SceneDelegate.scene(_:willConnectTo:options:)`.

### Creating a Window in Every Lifecycle Callback

Only create the window for a newly connected scene.

Do not create it in:

- `sceneDidBecomeActive(_:)`.
- `sceneWillEnterForeground(_:)`.
- `sceneDidEnterBackground(_:)`.

The window should survive foreground and background transitions.

### Forgetting to Retain the Window

Do not use only a local variable:

```swift
let window = UIWindow(windowScene: windowScene)
window.makeKeyAndVisible()
```

`makeKeyAndVisible()` does not guarantee that a local window remains strongly retained after the callback. Store it in `self.window`.

### Using UIScreen.main

Do not calculate a modern window with:

```swift
let window = UIWindow(frame: UIScreen.main.bounds)
```

Use the scene-provided `UIWindowScene`:

```swift
let window = UIWindow(windowScene: windowScene)
```

`UIScreen.main` is a poor fit for independent scenes and external displays.

### Treating App Lifecycle as Scene Lifecycle

A scene can become inactive while the application process remains active.

Two scenes can have different activation states.

Do not use one scene callback to update all windows as if they were one UI environment.

### Putting Feature Logic in SceneDelegate

Do not place the entire feature implementation inside `SceneDelegate`.

Keep scene setup, window ownership, and scene lifecycle orchestration in the delegate. Put data and feature behavior in dedicated models and view controllers.

### Acting on Every Callback Immediately

Do not send a network request on every foreground callback without cancellation or deduplication.

Foreground transitions can happen repeatedly.

Use meaningful refresh conditions, cancellation, or an existing refresh mechanism.

### Ignoring Connection Options

If the app supports URLs or user activities, connection options are the first place UIKit may provide them.

Do not ignore those values and wait for a later notification-only workflow.

Validate and process them according to the scene that UIKit is connecting.

## 19. Real-World Usage

### iPhone Apps

An iPhone app normally uses one scene, but it still uses the scene delegate for window setup and lifecycle callbacks.

This is why scene lifecycle remains important even when multiple windows are disabled.

### iPad Apps

On iPad, scenes allow:

- Multiple document windows.
- Independent editing contexts.
- Split-view or side-by-side window arrangements.
- Separate navigation state for each window.

Each scene should own only the UI state relevant to that window.

### Document-Based Apps

For document apps:

- The scene model can hold the document identifier.
- The scene delegate can restore a document activity.
- `sceneDidEnterBackground(_:)` can save document state.
- `sceneDidDisconnect(_:)` can release resources that cannot survive a disconnect.

The document itself should not be stored as a global singleton if one window can edit a separate copy.

### Multi-Account Apps

Each window might represent an account or workspace.

The scene delegate should not choose user accounts globally from background callbacks.

The scene or scene model should own the selected account identifier; a process-wide authentication service can handle shared credentials.

## 20. When to Use UISceneDelegate

Use it when:

- A scene needs a `UIWindow`.
- The app supports one or multiple UI scenes.
- A scene needs independent foreground and background behavior.
- Scene-specific state must be restored or saved.
- A scene must respond to URL or user activity connection options.

Avoid expanding it when:

- Application-wide setup belongs in `AppDelegate`.
- The operation belongs to a view controller or model.
- The app has no scene-specific state.
- A global service is being used as a hidden scene replacement.

## 21. Production Considerations

### Keep SceneDelegate Small

Scene delegates should generally contain:

- Window setup.
- Scene configuration.
- Scene lifecycle coordination.
- Delegation to a dedicated coordinator or state service.

They should not contain entire feature screens.

### Avoid Blocking Work

Do not perform synchronous disk, network, or database work during:

- `scene(_:willConnectTo:options:)`.
- `sceneDidBecomeActive(_:)`.
- `sceneWillEnterForeground(_:)`.

Prepare the window quickly. Start focused work asynchronously when the interface is ready.

### Save Meaningful State

Save:

- Stable identifiers.
- Navigation destinations.
- Selected document or workspace.
- Restoration data that can recreate UI state.

Do not save:

- Transient animation state.
- Expensive full object graphs.
- Secrets in unprotected user defaults.
- View instances as replacement scene state.

### Handle Missing or Invalid State

Restoration can fail or receive stale data.

The scene delegate should provide a valid fallback root or let the root view controller handle an empty state.

Never leave a scene connected to a window with no usable root.

## 22. Independent Practice

Add a private root-selection helper to `SceneDelegate`.

Start with this required shape:

```swift
private func makeRootViewController() -> UIViewController {
    // Your implementation goes here.
}
```

You must replace the placeholder implementation with a real selection method.

Then use the helper in `scene(_:willConnectTo:options:)`.

The helper can initially select one existing view controller, such as `ResponderHierarchyViewController`.

Expected verification:

1. The app still displays one window.
2. The selected view controller appears as root.
3. Switching to background and foreground does not create a duplicate window.
4. The root view controller remains stable between lifecycle callbacks.

Wait for your attempt before providing the solution.

## 23. Interview Perspective

A strong answer should explain that:

- `UISceneDelegate` receives lifecycle callbacks for one scene.
- `UIWindowSceneDelegate` specializes it for scenes that own windows.
- `AppDelegate` handles application-wide configuration and scene session requests.
- `SceneDelegate` creates the window and assigns the root view controller.
- `SceneDidEnterBackground` is used to save state and pause work.
- `sceneDidDisconnect` does not always mean the app process terminated.
- `UIScreen.main` should not be used to construct modern scene-owned windows.
- Scene state should belong to the scene or a dedicated model, not an arbitrary app-wide singleton.

A useful interview distinction is:

> `AppDelegate` chooses how a scene session is configured; `SceneDelegate` connects that scene to its window and UI lifecycle.