# Phase 1 - UIKit Fundamentals

# 8. UIApplicationDelegate

## 1. What Is UIApplicationDelegate?

`UIApplicationDelegate` is the protocol that defines application-wide callback methods for a UIKit application.

In a modern UIKit app, `AppDelegate` implements this protocol:

```swift
@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    // Application-wide delegate callbacks
}
```

In simple English:

> `UIApplicationDelegate` is UIKit's application-wide communication contract. UIKit calls it when process-level setup or application behavior is needed.

`AppDelegate` does not control the app continuously. It does not receive every touch or manage every screen. UIKit calls specific methods at important application-level moments.

The delegate solves these problems:

1. UIKit needs a place to perform setup when the app process starts.
2. UIKit needs to notify application code when scene sessions are created or discarded.
3. Application services need a stable process-wide owner.
4. UIKit needs a callback contract that works even though application behavior differs from app to app.

The implementation is a delegate, not a controller for the application's features. Keep it small and application-focused.

## 2. Why the AppDelegate Exists

iOS applications need a beginning, but normal UIKit projects do not require a hand-written `main()` function.

The `@main` attribute marks `AppDelegate` as the application's entry point:

```swift
@main
final class AppDelegate: UIResponder, UIApplicationDelegate
```

UIKit uses this entry point to:

1. Create the shared `UIApplication`.
2. Create the application delegate.
3. Call application launch methods.
4. Create or restore scene sessions.
5. Ask for application-level scene configurations.
6. Deliver scene session and application-wide callbacks.

The practical model is:

```text
Operating System
      |
      v
UIKit creates UIApplication
      |
      v
UIKit creates AppDelegate
      |
      v
application(_:didFinishLaunchingWithOptions:)
      |
      v
UIKit creates or restores UISceneSession objects
      |
      v
application(_:configurationForConnecting:options:)
      |
      v
UIKit creates SceneDelegate and UIWindowScene
```

`UIApplicationDelegate` owns process-level callbacks. `UIWindowSceneDelegate` owns UI and scene callbacks.

## 3. Important Terminology

### UIApplication

`UIApplication` represents the running application process.

Access it through:

```swift
UIApplication.shared
```

Do not create another application object. The system owns and initializes this shared instance.

### UIApplicationDelegate

`UIApplicationDelegate` is the protocol that defines application-level callbacks.

The protocol contains methods for:

- Initial launch.
- Scene configuration.
- Discarding scene sessions.
- Remote notifications.
- Application protection and memory warnings.
- Opening URLs and extension data.
- State restoration.
- Application-wide control of app behavior.

Not every method is required. UIKit calls the methods your delegate implements.

### AppDelegate

`AppDelegate` is the class that implements `UIApplicationDelegate`.

In this project:

```swift
@main
class AppDelegate: UIResponder, UIApplicationDelegate
```

It is application-wide infrastructure, not a substitute for a view controller, model, service, or coordinator.

### Application

An application instance represents the app process. iOS may run multiple UI scenes for the same application process, especially on iPad.

Application state is process-wide.

Scene state belongs to an individual UI scene.

### UISceneSession

A `UISceneSession` identifies and manages one scene's lifecycle and configuration.

One app can have:

- One main application scene.
- Multiple window scenes on iPad.
- Restored scenes.
- Scenes discarded by the system or the user.

The application delegate's scene session callbacks let the app participate in those application-wide scene operations.

### Launch Options

Launch options describe how or why the app launched.

Examples include:

- Opening a URL.
- Responding to a notification.
- Continuing an activity.
- Launching with a shortcut.
- Recovering a connection.

The launch callback receives them as:

```swift
[UIApplication.LaunchOptionsKey: Any]
```

## 4. UIApplicationDelegate Versus UIApplication

These objects have related but different responsibilities.

| Object | Role |
|---|---|
| `UIApplication` | Represents the running app and provides application-wide APIs |
| `UIApplicationDelegate` | A protocol for application-level callbacks |
| `AppDelegate` | The class implementing `UIApplicationDelegate` |
| `UIWindowSceneDelegate` | A protocol for a specific scene's UI lifecycle |
| `SceneDelegate` | The class implementing a scene delegate |

Use `UIApplication.shared` when application behavior is required:

```swift
UIApplication.shared.open(url)
UIApplication.shared.beginBackgroundTask(expirationHandler:)
```

Use `AppDelegate` to receive application-wide callbacks and perform application setup.

Do not make the app delegate call itself into every feature.

## 5. How `didFinishLaunchingWithOptions` Works

The launch callback is:

```swift
func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
) -> Bool
```

This callback executes after the app process and delegate have been initialized.

The return value tells UIKit whether the application successfully completed launch.

In ordinary UIKit apps:

```swift
return true
```

Returning `true` means the application handled launch normally.

Returning `false` means launch could not complete in the way the application implemented.

This callback is not the correct place to create a Scene-based window. In a modern app, `SceneDelegate.scene(_:willConnectTo:options:)` creates the window.

## 6. Practical Implementation

### What We Are Building

We will make the existing `AppDelegate` observable and application-focused:

1. Log when application launch starts.
2. Inspect launch option keys without printing sensitive values.
3. Provide a scene configuration for a new scene session.
4. Log when scene sessions are discarded.

No new Swift files or folders are required.

### Existing File Location

Modify only:

```text
UIKitExperiment/
└── AppDelegate.swift
```

Do not modify `SceneDelegate.swift`, feature controllers, or other files for this implementation.

The launch setup belongs in `AppDelegate`; scene UI setup belongs in `SceneDelegate`.

## 7. Complete AppDelegate Implementation

Open `AppDelegate.swift` and replace its contents with:

```swift
//
//  AppDelegate.swift
//  UIKitExperiment
//

import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
            [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        print("[AppDelegate] Application did finish launching")

        if let launchOptions, !launchOptions.isEmpty {
            let optionNames = launchOptions.keys
                .map(\.rawValue)
                .sorted()

            print("[AppDelegate] Launch option keys: \(optionNames)")
        } else {
            print("[AppDelegate] No launch options")
        }

        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        print(
            "[AppDelegate] Configuring scene with role:",
            connectingSceneSession.role.rawValue
        )

        return UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {
        print(
            "[AppDelegate] Discarded",
            sceneSessions.count,
            "scene session(s)"
        )
    }
}
```

The launch callback:

- Runs once for application process launch.
- Provides launch context through `launchOptions`.
- Prints only launch option names rather than potentially sensitive values.
- Returns `true` to report successful launch.

The scene configuration callback:

- Receives the newly connected scene session.
- Uses the session role in `UISceneConfiguration`.
- Returns a configuration that UIKit uses to create the scene delegate.

The discarded-session callback:

- Reports sessions that UIKit has discarded.
- Helps debug scene restoration and multi-window cleanup.
- Is not the primary place to remove scene-specific UI objects.

## 8. How Launch Options Should Be Used

The launch options dictionary can contain information about a URL, notification, shortcut, or activity.

Do not print values directly in production:

```swift
launchOptions?.forEach { key, value in
    print(key.rawValue, value)
}
```

URL and notification values may contain private or sensitive information.

It is safer to classify keys and route the actual value to a scene-aware component:

```swift
if let launchOptions,
   launchOptions[.url] != nil {
    print("[AppDelegate] Launch includes a URL")
}

if let launchOptions,
   launchOptions[.remoteNotification] != nil {
    print("[AppDelegate] Launch includes a remote notification")
}
```

In a Scene-based app, initial scene routing often belongs in `SceneDelegate`:

```swift
func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
) {
    if let urlContext = connectionOptions.urlContexts.first {
        print("[SceneDelegate] Initial URL:", urlContext.url)
    }
}
```

The app delegate may receive launch context, but scene-specific routing should remain in the scene responsible for displaying the content.

## 9. Application Setup Responsibilities

Reasonable AppDelegate responsibilities include:

- Global logging configuration.
- Third-party SDK initialization.
- Application appearance configuration.
- Analytics or telemetry initialization.
- Dependency container registration.
- Global remote notification setup.
- State restoration configuration.
- Process-wide notification observation.
- Selecting a scene configuration.

Do not add feature behavior to `AppDelegate`.

Examples of code that should remain elsewhere:

| Responsibility | Better Owner |
|---|---|
| Create the window | `SceneDelegate` |
| Select the root view controller | `SceneDelegate` |
| Feature navigation | Coordinator or router |
| Load task or profile data | Service and view model |
| Display a table or custom view | View controller and view |
| Pause visible animation | `SceneDelegate` or view controller |

Keeping responsibilities separate prevents `AppDelegate` from becoming a global feature container.

## 10. Component Communication

The callback flow is:

```text
@main
  |
  v
UIKit initializes UIApplication
  |
  v
AppDelegate is created
  |
  v
didFinishLaunchingWithOptions(_:_:)
  |
  v
UIKit creates or restores a UISceneSession
  |
  v
configurationForConnecting(_:options:)
  |
  v
UIKit creates SceneDelegate
  |
  v
SceneDelegate creates UIWindow
  |
  v
SceneDelegate sets the root view controller
```

Communication is callback-based:

- UIKit owns the application lifecycle.
- UIKit invokes `UIApplicationDelegate` methods on `AppDelegate`.
- UIKit invokes `UIWindowSceneDelegate` methods on `SceneDelegate`.
- `AppDelegate` should not directly invoke scene lifecycle methods.
- `SceneDelegate` should not replace application process setup that belongs to `AppDelegate`.

## 11. How to Run and Verify

1. Open `AppDelegate.swift`.
2. Replace it with the implementation above.
3. Choose an iPhone simulator.
4. Press `Cmd + R`.
5. Open Xcode's console.
6. Verify that launch and scene configuration messages appear.

Expected launch output will resemble:

```text
[AppDelegate] Application did finish launching
[AppDelegate] No launch options
[AppDelegate] Configuring scene with role: UIWindowSceneSessionRole.application
```

The role formatting may differ by Xcode or iOS version, but it should identify the application role.

To test the scene lifecycle:

1. Press `Cmd + Shift + H` to open the Home screen.
2. Reopen the app by tapping the simulator icon.
3. Observe any lifecycle output from `SceneDelegate`.

To test discarded scenes on iPad:

1. Run on an iPad simulator.
2. Enable multiple windows for the app.
3. Close a secondary window.
4. Observe the discarded scene session callback.

The callback can be called without a visible UI event on every launch. Scene restoration and platform state affect when UIKit discards sessions.

## 12. MainViewController Integration

This topic does not require `MainViewController` integration.

`MainViewController` would manage a screen or feature UI. `UIApplicationDelegate` operates above that UI at application startup.

The existing project already uses `SceneDelegate` to select the current root view controller. Keep this integration unchanged while testing `AppDelegate`.

Verify launch behavior through Xcode's console and scene lifecycle callbacks instead of adding application delegate code to a view controller.

Do not write an implementation that calls `didFinishLaunchingWithOptions` manually.

UIKit invokes lifecycle methods.

## 13. Practical Launch Sequence

The launch sequence is conceptually:

```text
1. UIKit initializes UIApplication.
2. UIKit creates AppDelegate.
3. didFinishLaunchingWithOptions is called.
4. UIApplicationDelegate setup completes.
5. UIKit creates or restores a scene session.
6. configurationForConnecting is called.
7. UIKit creates the scene configuration and SceneDelegate.
8. scene(_:willConnectTo:options:) creates the window.
9. The root view controller becomes visible.
10. The scene becomes active.
```

The app delegate callback is not where the visible interface is normally assembled.

In a Scene-based app:

- `AppDelegate` configures the app process.
- `SceneDelegate` configures each UI scene.
- `UIWindow` owns the view hierarchy.
- `UIViewController` owns and manages feature behavior.

## 14. Important UIApplicationDelegate Methods

The following methods are useful in real projects.

### didFinishLaunchingWithOptions

Use for application setup that must happen once:

```swift
func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions:
        [UIApplication.LaunchOptionsKey: Any]?
) -> Bool
```

Keep launch work fast and synchronous only when it is required before the first scene appears.

Move analytics SDK setup, logging configuration, and dependency registration here when they genuinely belong to application startup.

### configurationForConnecting

Use to provide scene configuration for a new scene session:

```swift
func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
) -> UISceneConfiguration
```

Use the session role and return the appropriate configuration.

Do not create a window here.

### didDiscardSceneSessions

Use to discard application-owned resources associated only with discarded sessions:

```swift
func application(
    _ application: UIApplication,
    didDiscardSceneSessions sceneSessions: Set<UISceneSession>
)
```

Do not delete persistent application data in this callback unless a discarded scene is genuinely associated with temporary state that should be removed.

### applicationDidBecomeActive

Older app delegate lifecycle callbacks can represent application-wide activity:

```swift
func applicationDidBecomeActive(_ application: UIApplication)
```

For visible UI work in a Scene-based app, prefer the corresponding `SceneDelegate` callback:

```swift
func sceneDidBecomeActive(_ scene: UIScene)
```

Use app delegate activity callbacks only for behavior that cannot belong to an individual scene.

## 15. Launch Time Best Practices

### 1. Keep Launch Work Fast

Avoid on the launch path:

- Large synchronous disk reads.
- Database migrations that block startup.
- Expensive JSON decoding.
- Multiple network requests.
- Heavy image processing.
- Long-running analytics initialization.

Show the interface first when optional setup can happen later.

### 2. Do Not Build the Window in AppDelegate

In a modern Scene-based app:

```swift
// Incorrect in AppDelegate
window = UIWindow(frame: UIScreen.main.bounds)
```

The current scene is a `UIWindowScene`:

```swift
let window = UIWindow(windowScene: windowScene)
```

Create and retain that window in `SceneDelegate`.

### 3. Do Not Create UIApplication

There is no app code constructor for a new application object.

Use:

```swift
UIApplication.shared
```

### 4. Do Not Store Scene-Specific UI State in AppDelegate

AppDelegate remains application-wide.

Store scene-specific state in:

- `SceneDelegate`.
- The root view controller.
- A scene-scoped model or coordinator.
- A scene identifier lookup in application infrastructure.

### 5. Do Not Duplicate Scene Lifecycle in AppDelegate

Modern Scene-based apps should not implement both app lifecycle and scene lifecycle callbacks for the same UI operation.

For example:

- App-wide remote notification configuration belongs in AppDelegate.
- Refreshing the visible feed belongs in SceneDelegate or the feed view controller.

### 6. Handle Launch Options Safely

Launch options can contain:

- URLs.
- Notification payloads.
- Handoff activities.
- Shortcut items.

Do not execute feature behavior directly inside the launch callback unless routing infrastructure intentionally handles it.

Prefer passing initial state to a scene-aware router or root view controller.

## 16. Common Mistakes

### Creating a Window in AppDelegate

Incorrect:

```swift
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
            [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}
```

This bypasses SceneDelegate and does not support correct scene lifecycle or modern multi-window behavior.

Use `SceneDelegate` for the window.

### Turning AppDelegate into a Feature Container

Do not place navigation, table view delegates, network requests, or data models inside `AppDelegate`.

The callback class should coordinate application-wide setup.

### Doing Slow Work Synchronously

Avoid:

```swift
func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions:
        [UIApplication.LaunchOptionsKey: Any]?
) -> Bool {
    performLargeDatabaseMigrationSynchronously()
    downloadAllUserDataSynchronously()
    return true
}
```

This delays launch and can make the app appear frozen.

### Assuming Launch Methods Run on the Scene

`didFinishLaunchingWithOptions` is not a scene lifecycle callback.

Scene UI state belongs to `SceneDelegate`.

### Manually Calling Delegate Methods

Do not write:

```swift
appDelegate.application(application, didFinishLaunchingWithOptions: nil)
```

UIKit invokes delegate methods. Calling them manually bypasses the framework lifecycle and can duplicate setup.

### Retaining the Wrong Object

Do not store a single view controller or UIWindow globally in AppDelegate when that UI belongs to a scene.

Scene objects are lifecycle-bound and may be created, disconnected, and restored separately.

### Logging Launch Option Values

Launch options may contain private URLs and notification identifiers.

Log option keys or a route category, not raw sensitive values.

## 17. When to Use UIApplicationDelegate

Use `UIApplicationDelegate` for:

- Application process startup setup.
- Scene session configuration.
- Discarded scene session cleanup.
- Application-wide framework configuration.
- Global service initialization.
- Application-level URL or notification configuration.
- Process-level state restoration setup.

Avoid `UIApplicationDelegate` for:

- View hierarchy creation.
- Root view controller selection in a modern Scene-based app.
- Individual table or collection behavior.
- Feature navigation.
- Scene-specific timers and animation.
- Scene-specific network refresh.
- Every lifecycle callback when the operation can belong to a scene.

## 18. Application Versus Scene Responsibility

```text
AppDelegate
  - Application process
  - Global framework setup
  - Scene session configuration
  - Discarded session callbacks

SceneDelegate
  - UIWindow
  - Root view controller
  - Scene lifecycle
  - Scene initial connection state
  - Scene-specific foreground behavior

UIViewController
  - Feature state
  - Feature events
  - Navigation
  - Presentation

UIView
  - Layout
  - Drawing
  - Reusable visual behavior
```

This division is one of UIKit's most important architectural patterns.

## 19. Industry Perspective

In production applications, launch setup is intentionally small.

A typical launch architecture is:

```text
AppDelegate
  -> Logging
  -> Analytics configuration
  -> Dependency container
  -> Scene session configuration

SceneDelegate
  -> UIWindow
  -> Root router
  -> Scene state restoration

Coordinator or Router
  -> Initial deep link routing
  -> Navigation

Feature View Controllers
  -> Feature behavior
```

This structure keeps application startup fast and avoids scene state becoming accidentally global.

### Production Considerations

- Measure launch time and identify synchronous startup work.
- Initialize optional SDKs only when needed.
- Keep launch configuration deterministic.
- Make app delegate setup repeatable in tests.
- Route URLs and notifications by scene or feature.
- Do not retain scene-specific UI in application-wide services.
- Clean up discarded scene resources when they are not shared.
- Avoid duplicate setup between app delegate and scene delegate.
- Keep launch option handling privacy-conscious.

### Common Junior Developer Mistakes

- Creating the window in `AppDelegate`.
- Using `AppDelegate` as a repository or network client.
- Starting global timers during launch.
- Assuming scene callbacks are app callbacks.
- Manually calling lifecycle methods.
- Printing notification payloads or deep-link URLs.
- Performing synchronous database or network work in launch.
- Retaining multiple scene view controllers in global properties.
- Writing navigation logic directly in launch callbacks.

### Interview Questions

**Q1: What is `UIApplicationDelegate`?**

It is the protocol implemented by `AppDelegate` to receive application-wide callbacks from UIKit.

**Q2: What is the difference between `AppDelegate` and `SceneDelegate`?**

`AppDelegate` manages application process setup and scene session coordination. `SceneDelegate` manages the UI lifecycle of one scene.

**Q3: Where should a Scene-based app create its window?**

In `SceneDelegate.scene(_:willConnectTo:options:)`.

**Q4: What does `didFinishLaunchingWithOptions` return?**

It returns a `Bool` that indicates whether launch was successfully completed.

**Q5: How should launch options be handled?**

Inspect their keys and route relevant values into scene-aware or feature-aware infrastructure. Do not log raw sensitive values.

**Q6: Should UI refresh happen in `AppDelegate.applicationDidBecomeActive(_:)`?**

Usually no. Scene-based UI refresh belongs in `SceneDelegate.sceneDidBecomeActive(_:)` or the root view controller because the app may have multiple scenes.

**Q7: Can an app have multiple scenes?**

Yes. iPad and other supported configurations can manage more than one UI scene for the same app process.

## 20. Independent Practice

Do not add a solution yet.

Modify only `AppDelegate.swift`.

Add a private stored property:

```swift
private var launchTime: Date?
```

Set it in `didFinishLaunchingWithOptions`.

Add a private computed property that prints the launch duration when `didDiscardSceneSessions` is called.

Do not add a timer, background task, or custom dependency.

Expected result:

- The launch time is recorded once.
- The discard callback prints a message such as:

```text
[AppDelegate] Discarded 1 scene session(s) 12.4 seconds after launch
```

The exact duration does not need to match.

Wait for my attempt before providing the solution.