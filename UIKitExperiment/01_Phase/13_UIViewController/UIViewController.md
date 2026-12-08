# Phase 1 - UIKit Fundamentals

# 13. UIViewController

## 1. What Is UIViewController?

`UIViewController` is the object that manages a screen or a clearly defined part of an interface.

In simple English:

> A view controller owns a view, coordinates screen behavior, responds to the application's lifecycle, and presents or removes the screen.

Every view controller has a `view` property:

```swift
let viewController = UIViewController()
print(viewController.view)
```

This `view` is the controller's root view. UIKit creates it when the controller's view is first requested. The controller then manages the root view's lifecycle and the views contained inside it.

`UIViewController` solves several problems:

1. It provides lifecycle callbacks such as `viewDidLoad()` and `viewDidAppear(_:)`.
2. It owns and presents one screen or screen segment.
3. It coordinates interaction events between views and application data.
4. It participates in navigation and modal presentation.
5. It participates in the responder chain and view hierarchy.
6. It updates the interface in response to state changes.

The conceptual relationship is:

```text
UIViewController
  └── owns
        └── UIView
              ├── UILabel
              ├── UIButton
              ├── UITextField
              └── Custom Subviews
```

A controller does not replace `UIView`; it manages and coordinates one or more views.

## 2. Why UIViewController Exists

UIKit separates screen management from drawing for the same reason it separates application data from presentation:

- Views should describe and lay out interface elements.
- Controllers should coordinate interface state and lifecycle.
- Models should represent application data and domain behavior.

Without a view controller, each view would need to know about navigation, presentation, lifecycle, data loading, and other screen responsibilities. That creates tightly coupled code that is difficult to reuse or test.

Use `UIViewController` to answer:

- Which view belongs to this screen?
- When should the screen prepare or update its interface?
- Where should the screen move after a user interaction?
- How should the screen appear or disappear?
- How should state changes affect the UI?

## 3. Important Terminology

### Root View

The root view is the `UIView` directly owned by the view controller:

```swift
viewController.view
```

It is not automatically a custom application view. The default implementation creates a plain `UIView`. Override `loadView()` only when creating the root view yourself.

### View Lifecycle

A view controller lifecycle is a sequence of callbacks that starts when UIKit loads its view and continues as the view appears and disappears:

```text
loadView()
  → viewDidLoad()
  → viewWillAppear(_:)
  → viewDidAppear(_:)
  → viewWillDisappear(_:)
  → viewDidDisappear(_:)
```

These callbacks are not application launch callbacks. A view controller can remain allocated while its view is not currently on screen.

### Presentation

Presentation means placing a controller on top of the current interface:

```swift
present(detailViewController, animated: true)
```

Modal presentation is handled by a presenting controller. UIKit creates and displays a presentation context, often a sheet or full-screen interface depending on configuration.

### Navigation

Navigation means moving through a stack of controllers:

```swift
navigationController?.pushViewController(detailViewController, animated: true)
```

The `UINavigationController` owns the stack and provides back navigation.

### Child View Controller

A child view controller owns a smaller screen region or reusable interface section:

```swift
addChild(childViewController)
containerView.addSubview(childViewController.view)
childViewController.didMove(toParent: self)
```

Child controllers are appropriate for embedded content such as a tab area, reusable panel, or separate feature view. Do not create child controllers merely to simplify a single normal screen.

### Container View Controller

UIKit uses container controllers to manage other controllers:

| Container | Purpose |
|---|---|
| `UINavigationController` | Push and pop a controller stack |
| `UITabBarController` | Switch between top-level feature controllers |
| `UISplitViewController` | Show master-detail layouts |
| `UIPageViewController` | Present controllers as swipable pages |

A container does not replace the responsibility of its child controllers.

### Responder

`UIViewController` inherits from `UIResponder`. It participates in UIKit event handling and can be part of the responder chain.

The important hierarchy is:

```text
UIViewController
  └── UIResponder
        └── NSObject
```

This means controllers are first-class UIKit objects and may participate in responder-chain behavior, but standard interaction handling should usually remain in controls and gesture recognizers.

## 4. UIViewController Versus UIView

| Aspect | UIViewController | UIView |
|---|---|---|
| Main responsibility | Screen coordination and lifecycle | Drawing and layout |
| Owns | A root view | Subviews |
| Loads data | Often receives or loads data | Usually receives already prepared presentation state |
| Handles actions | Coordinates button, delegate, and navigation actions | Displays controls and custom presentation |
| Lifetime | Often spans presentation or navigation | Usually lives with the view hierarchy |
| Reusable across screens | Usually less reusable | Often reusable |

A senior-level split is:

```text
UIViewController
  - loads or receives state
  - coordinates user actions
  - updates the view
  - presents or navigates to another screen

UIView
  - owns visual hierarchy
  - creates constraints
  - performs layout
  - exposes presentation methods
```

Do not put network calls inside a reusable view.

Do not put custom layout internals inside a controller when the view can own them.

## 5. The UIViewController Inheritance Hierarchy

The relevant hierarchy is:

```text
NSObject
  └── UIResponder
        └── UIViewController
              ├── UINavigationController
              ├── UITabBarController
              ├── UITableViewController
              ├── UICollectionViewController
              └── UISplitViewController
```

`UITableViewController` and `UICollectionViewController` are specialized controllers that own table or collection behavior.

They are convenient for simple standard screens. For custom layout or coordinated features, subclassing `UIViewController` and composing the standard UI components may be clearer.

## 6. How UIViewController View Loading Works

A view controller can create its view in three primary ways:

1. Let UIKit create a plain `UIView`.
2. Override `loadView()` and assign a custom view.
3. Provide a view through Interface Builder.

For a programmatic implementation, the usual custom pattern is:

```swift
private let contentView = ProfileView()

override func loadView() {
    view = contentView
}
```

UIKit calls `loadView()` only when the controller's view is requested. It performs the equivalent of a first-time view setup.

After loading:

```swift
override func viewDidLoad() {
    super.viewDidLoad()
    configureView()
}
```

`viewDidLoad()` is called once after the view has loaded and is available. Configure static interface details here, but avoid assuming that every appearance callback is a place to perform one-time setup.

Do not place this code directly in `loadView()`:

```swift
super.loadView()
```

`loadView()` is not normally called with `super.loadView()` when you assign `view` yourself. It is called by UIKit to create the initial view.

## 7. Complete UIViewController Lifecycle

### loadView()

Purpose:

- Create and assign the initial root view.

Use it when a custom view is the controller's complete root view.

Do not use it for one-time action setup or data loading.

### viewDidLoad()

Purpose:

- Configure static interface elements.
- Connect button actions.
- Configure delegates.
- Create model-observation relationships.
- Install child view controllers.

It is called once in the controller's lifetime, but only after the view hierarchy is loaded.

### viewWillAppear(_:)

Purpose:

- Prepare content immediately before the view becomes visible.
- Refresh state.
- Start presentation-specific observers.
- Adjust interface before the transition animation completes.

It can be called multiple times, for example after returning from another screen.

### viewIsAppearing(_:)

`viewIsAppearing(_:)` is available in modern iOS SDKs. It is called after layout has begun but before the appearance transition has fully completed.

It is useful for state that should react after the view is placed in the window and layout is being established.

```swift
override func viewIsAppearing(_ animated: Bool) {
    super.viewIsAppearing(animated)
    contentView.updateLayoutForCurrentTraits()
}
```

Do not make this callback your only place for initial setup.

### viewDidAppear(_:)

Purpose:

- Start animations.
- Start visible-screen sensors or camera work.
- Begin analytics screen tracking.
- Perform work that should happen only after the screen is visible.

Avoid expensive setup here that should happen in `viewDidLoad()`.

### viewWillDisappear(_:)

Purpose:

- Prepare to leave the screen.
- Stop one-time UI operations.
- Capture unsaved state.

Do not assume every user action is a safe place to persist state. Use appropriate domain and error handling.

### viewDidDisappear(_:)

Purpose:

- Release or stop appearance-specific resources.
- Stop timers.
- End screen tracking.

It is not guaranteed to mean permanent destruction. The controller can remain in memory in a navigation stack.

## 8. Safe Lifecycle Design

A useful lifecycle mapping is:

| Callback | Appropriate work |
|---|---|
| `loadView()` | Create the root view |
| `viewDidLoad()` | Wire actions, initial static setup |
| `viewWillAppear(_:)` | Refresh state, prepare appearance |
| `viewIsAppearing(_:)` | Trait or layout work after insertion |
| `viewDidAppear(_:)` | Start visible animations or tracking |
| `viewWillDisappear(_:)` | Stop visible work, capture state |
| `viewDidDisappear(_:)` | Clean up appearance resources |
| `deinit` | Rarely used; release unstructured resources |

Do not use `deinit` to solve unrelated retain cycles.

Use weak references for targets and closures that would otherwise retain the controller. UIKit target-action normally avoids a strong reference to `@objc` methods in the controller itself, but custom closures, timers, and delegates may need weak capture.

## 9. Practical Implementation

### What We Are Building

We will document a dedicated `UIViewController` demonstration that shows:

1. Programmatic custom root view creation.
2. `loadView()` and `viewDidLoad()`.
3. Appearance lifecycle callbacks.
4. Button action handling.
5. State-driven view updates.
6. A second controller presented by the demo.
7. Safe cleanup through lifecycle callbacks.

The implementation will remain isolated in the `13_UIViewController` topic folder.

### Proposed Folder Structure

```text
UIKitExperiment/
└── 01_Phase/
    └── 13_UIViewController/
        ├── UIViewController.md
        ├── Controllers/
        │   ├── UIViewControllerDemoViewController.swift
        │   └── DetailViewController.swift
        └── Views/
            └── UIViewControllerDemoView.swift
```

### Files to Create

| File | Responsibility |
|---|---|
| `Views/UIViewControllerDemoView.swift` | Defines the demo screen and layout |
| `Controllers/UIViewControllerDemoViewController.swift` | Coordinates state, actions, lifecycle, and presentation |
| `Controllers/DetailViewController.swift` | Demonstrates a second presented screen |

## 10. Complete View Implementation

Create `Views/UIViewControllerDemoView.swift`:

```swift
//
//  UIViewControllerDemoView.swift
//  UIKitExperiment
//

import UIKit

final class UIViewControllerDemoView: UIView {

    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "UIViewController Demonstration"
        label.font = .preferredFont(forTextStyle: .title1)
        label.textAlignment = .center
        label.adjustsFontForContentSizeCategory = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let statusLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let incrementButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Increment Count"
        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let presentButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Present Detail"
        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemBackground
        addSubviews()
        activateConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func addSubviews() {
        addSubview(titleLabel)
        addSubview(statusLabel)
        addSubview(incrementButton)
        addSubview(presentButton)
    }

    private func activateConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: safeAreaLayoutGuide.topAnchor,
                constant: 24
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),

            statusLabel.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 32
            ),
            statusLabel.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),
            statusLabel.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),

            incrementButton.topAnchor.constraint(
                equalTo: statusLabel.bottomAnchor,
                constant: 32
            ),
            incrementButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            incrementButton.widthAnchor.constraint(equalToConstant: 180),

            presentButton.topAnchor.constraint(
                equalTo: incrementButton.bottomAnchor,
                constant: 16
            ),
            presentButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            presentButton.widthAnchor.constraint(equalToConstant: 180)
        ])
    }

    func updateCount(_ count: Int) {
        statusLabel.text = """
        Current count: \(count)

        The controller owns this state and
        asks the view to update its text.
        """
    }

    func updateLifecycleStatus(_ status: String) {
        statusLabel.text = status
    }
}
```

The custom view owns layout and subviews. It does not know how the count is loaded or how presentation works.

## 11. Complete Controller Implementation

Create `Controllers/UIViewControllerDemoViewController.swift`:

```swift
//
//  UIViewControllerDemoViewController.swift
//  UIKitExperiment
//

import UIKit

final class UIViewControllerDemoViewController: UIViewController {

    private let demoView = UIViewControllerDemoView()
    private var count = 0

    override func loadView() {
        view = demoView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIViewController"
        configureActions()
        demoView.updateCount(count)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        print("UIViewControllerDemoViewController viewWillAppear")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print("UIViewControllerDemoViewController viewDidAppear")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        print("UIViewControllerDemoViewController viewWillDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        print("UIViewControllerDemoViewController viewDidDisappear")
    }

    private func configureActions() {
        demoView.incrementButton.addTarget(
            self,
            action: #selector(incrementCount),
            for: .touchUpInside
        )

        demoView.presentButton.addTarget(
            self,
            action: #selector(presentDetail),
            for: .touchUpInside
        )
    }

    @objc private func incrementCount() {
        count += 1
        demoView.updateCount(count)
    }

    @objc private func presentDetail() {
        let detail = DetailViewController(count: count)
        detail.modalPresentationStyle = .pageSheet
        present(detail, animated: true)
    }
}
```

Important decisions:

- `loadView()` assigns the custom root view.
- `viewDidLoad()` wires static actions and initializes content.
- The controller owns `count`.
- The view exposes only presentation methods.
- `presentDetail()` creates the detail controller and passes immutable input.

## 12. Complete Detail Controller Implementation

Create `Controllers/DetailViewController.swift`:

```swift
//
//  DetailViewController.swift
//  UIKitExperiment
//

import UIKit

final class DetailViewController: UIViewController {

    private let count: Int

    init(count: Int) {
        self.count = count
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground

        let label = UILabel()
        label.text = "Presented detail\nCount: \(count)"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Close", for: .normal)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(
            self,
            action: #selector(close),
            for: .touchUpInside
        )

        view.addSubview(label)
        view.addSubview(closeButton)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(
                equalTo: view.centerYAnchor,
                constant: -30
            ),

            closeButton.topAnchor.constraint(
                equalTo: label.bottomAnchor,
                constant: 24
            ),
            closeButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    @objc private func close() {
        dismiss(animated: true)
    }
}
```

The detail controller receives a value at initialization rather than reaching back into the demo controller.

This is a local unidirectional data flow:

```text
Parent controller count
  └── pass count as initializer input
        └── DetailViewController
              └── display count
```

## 13. SceneDelegate Integration

The project currently uses `SceneDelegate` to assign a launch root. For launch testing, replace the existing root selection with:

```swift
guard let windowScene = scene as? UIWindowScene else {
    assertionFailure("Expected a UIWindowScene")
    return
}

let window = UIWindow(windowScene: windowScene)
window.rootViewController = UIViewControllerDemoViewController()

self.window = window
window.makeKeyAndVisible()
```

Keep the rest of `SceneDelegate` unchanged.

For an application launch:

```text
SceneDelegate
  └── creates UIWindow
        └── assigns demo controller as root
              └── UIKit requests the controller view
                    └── loadView()
                    └── viewDidLoad()
```

Do not place the complete demo inside `SceneDelegate`. Scene setup belongs in `SceneDelegate`; screen behavior belongs in the controller and dedicated view.

## 14. Existing ViewController Integration

The existing project has `ViewController.swift`, so the demo can also be embedded through its existing launch structure.

If `ViewController` is the navigation root:

```swift
final class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "UIKit Topics"

        let demoViewController = UIViewControllerDemoViewController()
        navigationController?.pushViewController(
            demoViewController,
            animated: true
        )
    }
}
```

This is only appropriate if `ViewController` already sits inside a `UINavigationController`.

For a minimal direct presentation:

```swift
let demoViewController = UIViewControllerDemoViewController()
present(demoViewController, animated: true)
```

Do not place `UIViewControllerDemoView` or its constraints in `ViewController`. Keep implementation ownership in the dedicated topic folder.

## 15. Execution Flow

### 1. Application Launch

`SceneDelegate` creates a `UIWindow`, assigns `UIViewControllerDemoViewController` as the root, then makes the window key and visible.

### 2. Initial View Request

UIKit requests the controller's view. The controller's `demoView` property has already created a custom view.

`loadView()` assigns that custom view as `view`.

### 3. Initial Setup

UIKit calls `viewDidLoad()` after the root view is available.

The controller:

1. Sets the navigation title.
2. Configures button target actions.
3. Updates the custom view with the initial count.

### 4. Appearance

When the window presents the root controller:

```text
viewWillAppear(_:)
  → appearance transition
  → viewDidAppear(_:)
```

The console prints both appearance callbacks.

### 5. Count Interaction

The user taps **Increment Count**.

The button sends `incrementCount` to the controller:

```text
UIButton
  → target-action
  → incrementCount()
  → count += 1
  → demoView.updateCount(count)
  → statusLabel.text updated
```

### 6. Modal Presentation

The user taps **Present Detail**.

The controller:

1. Creates `DetailViewController`.
2. Passes `count`.
3. Sets page-sheet presentation.
4. Calls `present(_:animated:)`.

UIKit presents the detail controller modally.

### 7. Detail Dismissal

The close button calls `dismiss(animated:)`.

UIKit removes the detail controller and returns to the demo.

The original demo controller remains alive and retains its current count.

## 16. Component Communication

The communication structure is deliberately simple:

```text
UIViewControllerDemoViewController
  ├── owns count
  ├── owns UIViewControllerDemoView
  ├── receives UIButton target-action events
  ├── updates demoView through public methods
  └── passes count to DetailViewController

UIViewControllerDemoView
  ├── owns labels and buttons
  ├── owns layout constraints
  └── exposes methods for presentation state

DetailViewController
  └── receives immutable count input
```

Avoid exposing the controller's private subviews to unrelated objects.

If the detail controller needs to report state back to the parent, use a closure or a delegate. Do not make the detail controller call private methods on its presenter.

## 17. How to Run and Verify

1. Create `Views/UIViewControllerDemoView.swift`.
2. Create `Controllers/UIViewControllerDemoViewController.swift`.
3. Create `Controllers/DetailViewController.swift`.
4. Add all Swift files to the `UIKitExperiment` Xcode target.
5. Set `UIViewControllerDemoViewController()` as the launch root in `SceneDelegate`.
6. Build and run on an iPhone simulator.
7. Confirm the title `UIViewController Demonstration` appears.
8. Confirm the status begins with `Current count: 0`.
9. Tap **Increment Count** several times.
10. Confirm the count increases.
11. Tap **Present Detail**.
12. Confirm the page sheet shows the current count.
13. Tap **Close**.
14. Confirm the sheet closes and the count remains unchanged.
15. Inspect the Xcode console for the lifecycle print statements.

If the implementation does not appear:

- Confirm all files belong to the active Xcode target.
- Confirm `loadView()` assigns `demoView`.
- Confirm `SceneDelegate` references the correct controller.
- Confirm constrained views set `translatesAutoresizingMaskIntoConstraints = false`.
- Confirm button target actions use `@objc` methods.
- Confirm `super.viewDidLoad()` and appearance `super` calls remain in place.

## 18. Expected Output

The launch screen should show:

- A centered title.
- A body status label.
- An **Increment Count** button.
- A **Present Detail** button.

The initial status should read:

```text
Current count: 0

The controller owns this state and
asks the view to update its text.
```

After incrementing to three, the status should read:

```text
Current count: 3

The controller owns this state and
asks the view to update its text.
```

The detail sheet should show:

```text
Presented detail
Count: 3
```

After closing and reopening the detail, it should show the latest count held by the parent controller.

## 19. Lifecycle State Versus View State

The controller's count is persistent controller state:

```swift
private var count = 0
```

The label text is presentation state:

```swift
statusLabel.text = "Current count: \(count)"
```

Do not store authoritative application state in a label.

Do not update a local count inside a view and expect the controller to discover it later. The controller should own feature state, or the state should belong to an explicitly managed model.

## 20. Retain Cycles and Closures

Be careful with closures that capture `self`:

```swift
timerClosure = { [weak self] in
    self?.refreshContent()
}
```

Use `[weak self]` when the closure is stored strongly and the controller should not be responsible for keeping itself alive.

Do not automatically weaken every closure. The correct ownership depends on who retains whom:

```text
Controller strongly retains timer
  timer strongly retains controller
    = retain cycle
```

Breaking that cycle requires weak capture or invalidating the timer in the correct lifecycle callback.

## 21. Presentation and Navigation

Use modal presentation for:

- Focused tasks.
- Forms that should complete or cancel.
- Temporary detail pages.
- Authentication or purchase flows.

Use `UINavigationController` for:

- Hierarchical flows.
- Drilling into detail.
- Sequential content with a Back button.
- Master-detail navigation patterns.

Use child view controllers for:

- Embedded reusable interface regions.
- Container composition.
- Splitting a large screen into independently managed sections.

Do not present one controller repeatedly on top of itself. Guard presentation state or disable controls while a modal task is active.

## 22. Child View Controller Requirements

When adding a child:

```swift
addChild(child)
containerView.addSubview(child.view)
child.view.frame = containerView.bounds
child.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
child.didMove(toParent: self)
```

When removing a child:

```swift
child.willMove(toParent: nil)
child.view.removeFromSuperview()
child.removeFromParent()
```

Do not forget the parent-child notification calls. Without `didMove(toParent:)`, UIKit does not complete normal child-controller lifecycle integration correctly.

Use Auto Layout instead of autoresizing masks for constraints-based layouts:

```swift
child.view.translatesAutoresizingMaskIntoConstraints = false

NSLayoutConstraint.activate([
    child.view.topAnchor.constraint(equalTo: containerView.topAnchor),
    child.view.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
    child.view.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
    child.view.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
])
```

## 23. Common Mistakes

### 1. Loading Data in Every Appearance Callback

`viewDidAppear(_:)` can run repeatedly. Work such as network requests or analytics state may need deduplication or a specific refresh policy.

Prefer a clear state decision:

- Initial load in `viewDidLoad()` or an asynchronous setup method.
- Refresh in `viewWillAppear(_:)` only when the screen must always reflect external state.
- Cache or observe updates when frequent refreshes are unnecessary.

### 2. Running One-Time Setup in loadView()

`loadView()` is for creating the initial view. Do not connect all actions or start timers there.

Use `viewDidLoad()` for static setup after the view exists.

### 3. Not Calling super

Override callbacks but do not remove required super calls:

```swift
override func viewDidLoad() {
    super.viewDidLoad()
}
```

UIKit behavior may depend on the superclass implementation.

### 4. Creating Views in viewDidAppear()

Do not repeatedly create views or constraints in appearance callbacks.

Create the hierarchy once. Update existing state and constraints in a controlled way.

### 5. Putting Layout Internals in the Controller

If a custom view has many subviews and constraints, move layout setup into the view:

```swift
final class ProfileCardView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureHierarchy()
    }
}
```

The controller should call presentation methods, not manually manipulate private subviews.

### 6. Ignoring Presentation State

A controller can be presented, pushed, added as a child, or removed.

Do not assume:

- `viewDidLoad()` means the view is visible.
- `viewDidDisappear()` means the controller is deallocated.
- A navigation controller always exists.
- A presenting controller always exists.

Use optional checks where container relationship is not guaranteed.

### 7. Capturing Strongly in Stored Closures

Stored closures can create retain cycles. Use `[weak self]` and weak delegates when the owner and closure have potentially cyclic ownership.

### 8. Overusing UIViewController Subclasses

Do not create a unique view controller for every reused visual card.

Create a view subclass or composable view for reusable content. Create a controller for a screen or a clearly owned screen region.

### 9. Forgetting to Dismiss or Pop

When a modal task completes:

```swift
dismiss(animated: true)
```

When navigating through a stack:

```swift
navigationController?.popViewController(animated: true)
```

Do not leave temporary controllers visible after their task has completed.

### 10. Performing Side Effects in deinit

`deinit` can be useful for removing observers or invalidating resources, but it is not an appearance lifecycle substitute.

Stop visible-screen work in `viewDidDisappear(_:)` and remove observers explicitly through lifecycle or observation APIs.

## 24. Real-World Production Use

### Authentication Flow

A login controller receives user input, validates the form, calls an authentication service, and presents or dismisses the flow.

The controller owns navigation and service coordination. A custom input view owns layout and validation presentation.

### Profile Screen

A profile controller loads or receives a profile model, updates a custom profile view, and presents editing screens.

The controller does not calculate label frames or manually lay out all profile sections.

### Settings Screen

A settings controller may own a table view and its data source behavior.

The controller manages state and the table view displays rows. Avoid coupling settings row data directly to visual labels.

### Embedded Dashboard

A dashboard controller creates child controllers for weather, activity, and notifications.

Each child owns one feature region and communicates state upward through a delegate or observation API.

## 25. When to Use UIViewController

Use `UIViewController` when:

- A screen needs an ownership and lifecycle boundary.
- A view needs navigation or presentation coordination.
- Interaction must change application state.
- The interface needs appearance and disappearance callbacks.
- A feature needs to be embedded as a child or container.

Avoid using `UIViewController` for:

- A reusable card that has no screen-level lifecycle.
- A small control that can be implemented as `UIView` or `UIControl`.
- Every visual grouping inside a single screen.
- Logic that belongs in a model or service.

## 26. Interview Perspective

### 1. What is UIViewController?

`UIViewController` manages a screen or screen region. It owns a root view and coordinates its lifecycle, presentation, interactions, and child relationships.

### 2. What happens when a view controller loads?

When UIKit needs the view, it calls `loadView()`. The controller creates or receives a root view. UIKit then calls `viewDidLoad()`.

### 3. What is the difference between loadView and viewDidLoad?

`loadView()` creates the root view.

`viewDidLoad()` performs setup after the root view has loaded.

Do not perform static action setup in `loadView()` merely because it runs during view creation.

### 4. What is the difference between viewDidAppear and viewDidDisappear?

`viewDidAppear(_:)` means the view finished becoming visible.

`viewDidDisappear(_:)` means the view finished leaving the visible area.

Neither callback by itself means the controller is permanently destroyed.

### 5. How does presentation differ from navigation?

Presentation adds a controller in a modal presentation context.

Navigation pushes and pops controllers in a stack owned by `UINavigationController`.

### 6. How should a controller communicate with a child?

Use explicit parent-child setup, a delegate, a closure, or a shared state mechanism appropriate to the feature. Pass only the required data.

### 7. How should a view controller communicate with a view?

The controller owns feature state and behavior. The view owns hierarchy and layout. The controller configures the view through public methods or typed state updates.

### 8. Why should view controllers remain lightweight?

Large view controllers mix data loading, layout, user actions, navigation, network behavior, state observation, and presentation. This increases coupling and testing difficulty.

Production code separates responsibilities into views, coordinators, view models, services, or other established abstractions when those abstractions solve a real problem.

### 9. What is a retain cycle?

A retain cycle occurs when objects hold strong references to each other and neither can be released.

For example, a strongly retained closure can capture a controller while the controller strongly retains the closure.

Use weak capture or explicit lifecycle cleanup when the ownership graph creates a cycle.

### 10. What is a child view controller?

A child view controller is owned by a parent and manages an embedded interface region.

Parent-child setup requires `addChild(_:)`, hierarchy insertion, `didMove(toParent:)`, and removal notifications.

## 27. Independent Practice

Add a **Reset Count** button to the implementation.

The expected behavior:

1. The button is created in `UIViewControllerDemoView`.
2. The demo controller connects it to a reset action.
3. Tapping the button changes `count` to `0`.
4. The status label updates through `demoView.updateCount(count)`.
5. Presenting detail after a reset shows `Count: 0`.
6. The reset button must not directly manipulate the status label or state of the detail controller.

Expected result:

```text
Current count: 0

The controller owns this state and
asks the view to update its text.
```

Wait for your implementation attempt before requesting the solution.