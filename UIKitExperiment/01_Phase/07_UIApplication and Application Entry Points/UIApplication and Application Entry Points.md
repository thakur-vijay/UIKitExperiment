# Phase 1 - UIKit Fundamentals

# 7. UIApplication and Application Entry Points

## 1. What Are UIApplication and Application Entry Points?

`UIApplication` is the UIApplication object that represents the running iOS application.

It coordinates the application process and communicates with the operating system. Its responsibilities include:

- Receiving application lifecycle events.
- Dispatching user events and remote notifications to the app.
- Maintaining application-wide state.
- Managing the app's open URLs and extensions.
- Coordinating scenes in a modern iOS application.
- Handling common app actions such as becoming active or moving to the background.

In simple English:

> An application entry point is where UIKit hands control to code that you own.

There are two important entry-point models:

1. The application entry point, where UIKit starts the app process.
2. The scene entry point, where UIKit creates the UI environment for one window and its view controllers.

For modern iOS apps, both models work together:

```text
Operating system
      |
      v
UIKit starts the application
      |
      v
AppDelegate
      |
      v
UISceneSession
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

`AppDelegate` manages application-wide setup. `SceneDelegate` manages the lifecycle and UI state of an individual scene.

## 2. Why UIApplication and Entry Points Exist

iOS applications do not begin with `main()` in Swift source code written for normal UIKit projects.

The `@main` attribute marks the application entry point. UIKit calls the generated startup code and then creates the application delegate:

```swift
@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    // Application-wide delegate methods
}
```

The entry points solve three important problems:

1. UIKit needs a reliable place to perform setup before showing UI.
2. iOS needs to notify the app about process-wide and scene-specific state changes.
3. Modern iOS devices may have several UI scenes for an application, so UI lifecycle state must be scoped to each scene.

The application and scene entry points are therefore coordination objects, not places for the complete feature implementation.

## 3. Important Terminology

### Application Entry Point

The application entry point is the code UIKit executes when it starts the app process.

In this project, it is the `AppDelegate` class marked with `@main`.

### AppDelegate

`AppDelegate` is an application delegate.

It is notified about application-wide events such as:

- Initial launch.
- Creating scene configurations.
- Discarding scene sessions.
- Application-level background behavior.

Keep process-wide setup here, including third-party framework setup and application-level configuration that must happen once.

### UIApplicationDelegate

`UIApplicationDelegate` is the protocol implemented by `AppDelegate`.

It defines callbacks that the system invokes throughout the application's lifecycle.

### UIApplication

`UIApplication` is a `UIResponder` subclass that represents the running app.

You can access the shared instance:

```swift
UIApplication.shared
```

Do not create another `UIApplication` instance. It is a system-managed singleton.

### UIScene

A scene represents one instance of the app's UI.

Examples include:

- The main iPhone window.
- A second window on iPad.
- A window created for a supported multi-window workflow.

### UIWindowScene

`UIWindowScene` is the scene that owns an application window and its interface.

It is part of the scene hierarchy:

```text
UIScene
└── UIWindowScene
    └── UIWindow
        └── UIViewController
```

### UIWindow

`UIWindow` is the container that presents a view controller hierarchy on screen.

A modern scene normally creates a window in `SceneDelegate.scene(_:willConnectTo:options:)`.

### SceneDelegate

`SceneDelegate` manages lifecycle events for one scene.

Its callbacks describe transitions such as:

- Connecting the scene.
- Becoming active.
- Moving into the foreground.
- Moving into the background.
- Disconnecting.

Each scene can have a separate `SceneDelegate` instance.

## 4. UIApplication Versus AppDelegate

These two objects have related but different roles.

| Object | Responsibility |
|---|---|
| `UIApplication` | System-facing application object that dispatches events and coordinates app behavior |
| `AppDelegate` | Application-level delegate containing setup and callback methods |
| `SceneDelegate` | Scene-level UI lifecycle and window setup |

Do not put every lifecycle method in `AppDelegate` in a Scene-based app. UIKit will ask the scene delegate for UI transitions associated with a scene.

Use `AppDelegate` for application-wide configuration.

Use `SceneDelegate` for window and scene UI configuration.

## 5. How Launch Works

The normal launch sequence is:

```text
1. Operating system launches the app process.
2. UIKit uses the @main entry point.
3. UIApplication.shared is initialized.
4. AppDelegate is created.
5. application(_:didFinishLaunchingWithOptions:) is called.
6. UIKit creates or restores UISceneSession instances.
7. AppDelegate provides a UISceneConfiguration.
8. UIKit creates a scene and its SceneDelegate.
9. scene(_:willConnectTo:options:) is called.
10. SceneDelegate creates a UIWindow.
11. SceneDelegate assigns a root view controller.
12. window.makeKeyAndVisible() displays the interface.
```

The app delegate call does not create the visible window in a normal Scene-based app. The scene delegate creates and owns the window.

## 6. Practical Implementation

### What We Are Building

We will make the existing launch entry points explicit and observable:

1. Record application launch in `AppDelegate`.
2. Print a scene lifecycle trace from `SceneDelegate`.
3. Keep the existing root view controller selection.
4. Verify that launch reaches the window and scene lifecycle callbacks correctly.

No new files or folders are needed for this topic.

### Existing File Locations

Modify only these existing files:

```text
UIKitExperiment/
├── AppDelegate.swift
└── SceneDelegate.swift
```

Do not create a separate application, window, or scene implementation.

## 7. AppDelegate Implementation

Open `AppDelegate.swift`.

Replace the launch method with a complete implementation:

```swift
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        print("[App] didFinishLaunching")

        let launchOptionsText = launchOptions?.keys
            .map { $0.rawValue }
            .sorted()
            .joined(separator: ", ")

        if let launchOptionsText, !launchOptionsText.isEmpty {
            print("[App] launch options: \(launchOptionsText)")
        } else {
            print("[App] launched without launch options")
        }

        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        print("[App] creating scene for role: \(connectingSceneSession.role)")

        return UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {
        print("[App] discarded \(sceneSessions.count) scene session(s)")
    }
}
```

The launch callback should perform setup and return `true`.

Returning `false` would indicate that the application could not handle initial launch.

Do not print launch options in production if they may contain sensitive or private state.

## 8. SceneDelegate Implementation

Open `SceneDelegate.swift`.

Use this complete scene lifecycle structure:

```swift
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        print("[Scene] willConnect")

        guard let windowScene = scene as? UIWindowScene else {
            print("[Scene] expected UIWindowScene, received \(type(of: scene))")
            return
        }

        let window = UIWindow(windowScene: windowScene)
        let rootViewController = ResponderHierarchyViewController()

        window.rootViewController = rootViewController
        self.window = window

        window.makeKeyAndVisible()
        print("[Scene] window connected")
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        print("[Scene] didDisconnect")
        window = nil
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        print("[Scene] didBecomeActive")
    }

    func sceneWillResignActive(_ scene: UIScene) {
        print("[Scene] willResignActive")
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        print("[Scene] willEnterForeground")
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        print("[Scene] didEnterBackground")
    }
}
```

The code:

- Verifies that the scene is a `UIWindowScene`.
- Creates the window with that scene.
- Assigns the responder hierarchy screen as the root view controller.
- Makes the window key and visible.
- Stores the window as a strongly referenced property.

Do not create a new `UIWindow` without storing it. A local window that has no reference can disappear from the active scene hierarchy.

## 9. Application Versus Scene Launch Options

Application launch options describe process-level launch information.

Scene connection options describe why and how a particular scene was opened.

For example, a scene may connect because:

- The system creates the main window.
- The app opens a second window.
- The app receives a URL.
- The app restores a scene.
- The app receives a handoff or shortcut request.

The `willConnect` method can inspect `connectionOptions` for URL contexts or shortcut items:

```swift
func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
) {
    if let urlContext = connectionOptions.urlContexts.first {
        print("[Scene] opening URL:", urlContext.url)
    }

    if let shortcut = connectionOptions.shortcutItem {
        print("[Scene] shortcut:", shortcut.type)
    }
}
```

Use these values to pass initial scene state into the root view controller when the feature requires it.

Do not delay UI creation by waiting for optional launch work that does not block interface startup.

## 10. Component Communication

The component flow is:

```text
UIKit
  -> initializes UIApplication
  -> calls AppDelegate launch callback
  -> creates UIWindowScene and UISceneSession
  -> calls SceneDelegate connection callback
  -> creates UIWindow
  -> assigns the root UIViewController
  -> makes the window key and visible
```

Communication is callback-based:

- UIKit calls `UIApplicationDelegate` methods on `AppDelegate`.
- UIKit calls `UIWindowSceneDelegate` methods on `SceneDelegate`.
- `SceneDelegate` creates and owns `UIWindow`.
- `UIWindow` owns and presents the root view controller.
- The root view controller owns and manages its view hierarchy.

The objects communicate indirectly through delegate callbacks rather than by manually calling lifecycle methods.

## 11. How to Run and Verify

1. Open `AppDelegate.swift`.
2. Add the launch callback implementation.
3. Open `SceneDelegate.swift`.
4. Add the scene lifecycle implementation.
5. Confirm `ResponderHierarchyViewController` exists in the project.
6. Select an iPhone simulator.
7. Press `Cmd + R`.
8. Open Xcode's console and observe the launch output.

Expected launch sequence:

```text
[App] didFinishLaunching
[App] creating scene for role: UIWindowSceneSessionRole.application
[Scene] willConnect
[Scene] window connected
[Scene] didBecomeActive
```

You may also see scene activation callbacks in an order affected by simulator, system state, or scene restoration.

To verify lifecycle transitions:

1. Press `Cmd + Shift + H` to open the simulator Home screen.
2. The scene should enter the background.
3. Reopen the app.
4. The scene should become active again.

Observe these callbacks:

- `sceneDidEnterBackground(_:)`
- `sceneWillEnterForeground(_:)`
- `sceneDidBecomeActive(_:)`

Do not use lifecycle callbacks to force UI transitions. UIKit owns the active, inactive, foreground, and background state.

## 12. Existing Project Integration

This project already uses a Scene-based application and an existing `SceneDelegate`.

The topic implementation belongs in the existing launch files:

```text
AppDelegate.swift
  - application launch setup
  - scene configuration

SceneDelegate.swift
  - create UIWindow
  - assign root view controller
  - observe scene lifecycle
```

There is no separate topic controller to integrate through a `MainViewController`. This topic controls application startup and scene setup, so the existing root view controller is selected directly in `SceneDelegate`.

For this project, keep the real implementation in the two existing entry-point files and switch the `rootViewController` line to the topic screen you are testing.

## 13. Execution Flow

### Application Launch

UIKit starts `UIApplication` and calls `AppDelegate.application(_:didFinishLaunchingWithOptions:)`.

This is the earliest normal callback available in application code. It should not create the window or force UI to appear because scene setup is handled separately.

### Scene Connection

UIKit creates a `UIWindowScene` and calls `SceneDelegate.scene(_:willConnectTo:options:)`.

The scene delegate creates `UIWindow`, assigns the root view controller, and makes the window visible.

### Scene State

The operating system calls scene lifecycle methods whenever the scene changes state:

```text
Foreground
  -> Become active
  -> Resign active
  -> Enter foreground
  -> Enter background
  -> Disconnect
```

For UI updates, use `sceneDidBecomeActive(_:)`.

For pausing work, use `sceneWillResignActive(_:)` or `sceneDidEnterBackground(_:)`.

For restarting work, use `sceneWillEnterForeground(_:)` or `sceneDidBecomeActive(_:)`.

## 14. Practical Responsibilities

### Put in AppDelegate

- App-wide framework configuration.
- Global logging setup.
- Push notification registration if registration belongs before scene setup.
- Application-level remote control or URL configuration.
- Application scene session behavior.

### Put in SceneDelegate

- Window creation.
- Root view controller selection.
- URL or shortcut handling specific to a scene.
- Scene foreground and background UI behavior.
- Scene-specific state restoration.

### Put in a View Controller

- Feature UI.
- Feature events.
- Data loading for that screen.
- View controller presentation and navigation.

### Put in a UIView

- Visual layout.
- Drawing.
- Reusable presentation behavior.

Keeping responsibilities separated makes entry-point code readable and prevents one delegate from becoming a feature service container.

## 15. When to Use Each Callback

### didFinishLaunchingWithOptions

Use it for setup that must happen once when the app process launches.

Examples:

- Configure a logging system.
- Register a dependency container.
- Initialize an analytics SDK.
- Set global appearance configuration.

Do not perform expensive synchronous work here. A slow launch callback makes the app feel slow before UIKit presents the interface.

### configurationForConnecting

Use it when UIKit needs a scene configuration for a new scene session.

Usually, return the standard configuration using the requested role.

### willConnectTo

Use it to create the window and prepare initial UI.

This is the primary Scene-based entry point for your application interface.

### sceneDidBecomeActive

Use it to resume UI behavior after interruption.

Examples:

- Resume a timer when appropriate.
- Refresh stale visible data.
- Restart a camera preview.

Do not start every network request every time the app becomes active unless its data has actually become stale.

### sceneDidEnterBackground

Use it to stop timers and prepare scene state for suspension.

Examples:

- Pause UI animation.
- Save lightweight scene state.
- Stop active work that should not continue in the background.

Save important persistent state earlier or with a background task when appropriate. UIKit's background callbacks are time-limited.

## 16. Common Mistakes

### Creating a Window in AppDelegate

The Scene-based project should create the window in `SceneDelegate`.

Creating it in `AppDelegate` couples window setup to application startup and does not correctly support separate scenes.

### Creating More Than One Application Instance

Use `UIApplication.shared`.

There is no valid reason for application code to allocate another `UIApplication`.

### Treating the AppDelegate as a General Feature Container

Do not place network services, view controllers, and feature logic in `AppDelegate`.

It should coordinate application-wide setup and delegate callbacks.

### Ignoring the Scene Separation

Do not store scene-specific UI state in `AppDelegate`.

Store it in the scene, its root view controller, or an appropriate scene-scoped model.

### Putting Slow Work in Launch

Avoid synchronous disk reads, large migrations, and network requests before the window is usable.

Move optional work off the launch critical path.

### Forgetting to Store the Window

`SceneDelegate.window` should retain the window.

Do not only assign a local `UIWindow` and assume UIKit will retain it.

### Manually Controlling Lifecycle Transitions

Do not call scene lifecycle methods yourself.

They are callbacks invoked by UIKit and the system.

## 17. UIApplication APIs Used by Real Applications

Common application APIs include:

```swift
UIApplication.shared.open(url)
UIApplication.shared.registerForRemoteNotifications()
UIApplication.shared.supportsAlternateIcons
UIApplication.shared.connectedScenes
UIApplication.shared.applicationState
```

Use these APIs only when their actual behavior is needed.

For example, opening a URL should check support when the operation's result matters:

```swift
UIApplication.shared.open(url, options: [:]) { accepted in
    print("[App] URL open accepted:", accepted)
}
```

Do not assume that opening a URL means the destination app will remain available or that the operation will succeed.

## 18. Deep Linking and Scene Entry

Deep links may arrive during initial launch or while the app is already running.

Handle initial URL contexts in:

```swift
connectionOptions.urlContexts
```

Handle URLs while a scene is already active in:

```swift
func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    guard let url = URLContexts.first?.url else { return }
    print("[Scene] opened URL:", url)
}
```

Pass the URL to the feature responsible for routing it. Do not parse and execute unrelated feature behavior directly inside `SceneDelegate`.

## 19. iOS 12 and Modern UIScene Applications

Older UIKit applications may use lifecycle callbacks that arrive directly in `AppDelegate`:

```swift
applicationDidBecomeActive(_:)
applicationWillResignActive(_:)
applicationDidEnterBackground(_:)
applicationWillEnterForeground(_:)
```

Modern Scene-based applications should use the corresponding scene callbacks instead for UI work.

Only retain an older app delegate lifecycle callback when it is appropriate for application-wide work that cannot belong to a specific scene.

Do not duplicate scene behavior in both `AppDelegate` and `SceneDelegate`.

## 20. Independence Practice

Make one direct modification to `SceneDelegate`.

Add a property that stores the name of the active root view controller, then print it whenever the scene becomes active.

Expected result:

```text
[Scene] active root: ResponderHierarchyViewController
```

Use actual Swift code and modify `SceneDelegate` without creating any new files.

Wait for your attempt before asking for the solution.

## 21. Industry Perspective

In professional UIKit applications, launch code is intentionally small.

The preferred structure is:

- `AppDelegate`: application and framework setup.
- `SceneDelegate`: window and scene setup.
- Coordinators or routers: navigation and deep-link routing.
- View controllers: feature behavior.
- Services: reusable application infrastructure.

When adding multi-window support, scene-scoped state becomes especially important. Two scenes should not accidentally share a window or view controller instance.

Common production considerations include:

- Launch-time performance.
- Scene restoration.
- Deep links and shortcuts.
- Background state.
- Memory cleanup.
- Crash-safe state restoration.
- Avoiding duplicate setup when scenes reconnect.

Relevant interview questions include:

- What is the role of `UIApplication`?
- What is the difference between `AppDelegate` and `SceneDelegate`?
- Where should the window be created in a Scene-based app?
- What happens when `didFinishLaunchingWithOptions` returns?
- How does iOS support multiple scenes?
- Which lifecycle callback should pause scene work?