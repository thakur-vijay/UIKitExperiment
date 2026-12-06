# Phase 1 - UIKit Fundamentals

# 12. UIView

## 1. What Is UIView?

`UIView` is the base class for rectangular areas that UIKit draws, lays out, and displays on screen.

In simple English:

> A `UIView` is a visual object with a location, size, appearance, subviews, and layout behavior.

UIKit provides `UIView` to solve the following problems:

1. It provides a common way to draw and place visual objects.
2. It provides a view hierarchy through parent and child relationships.
3. It provides coordinate systems through `frame` and `bounds`.
4. It provides Auto Layout support through constraints and layout events.
5. It allows controls, labels, containers, tables, collection views, and custom content to share common behavior.

A typical hierarchy is:

```text
UIWindow
  └── UIViewController.view
        ├── UILabel
        ├── UIButton
        ├── UIImageView
        └── CustomContainerView
              └── CustomChildView
```

UIKit creates the relationship using `addSubview(_:)`. A parent view owns the layout and presentation area of its direct subviews.

## 2. Why UIView Exists

UIKit needs an object that can answer questions for visual content:

- Where should this object appear?
- What area belongs to this object?
- Which objects are drawn on top of it?
- How should it respond to changes in its parent size?
- How should it draw or arrange its content?
- How should touch hit testing reach the correct object?

`UIView` supplies this base behavior. Specialized subclasses add purpose:

| Class | Purpose |
|---|---|
| `UILabel` | Displays text |
| `UIButton` | Displays and receives control actions |
| `UIImageView` | Displays images |
| `UIScrollView` | Provides scrolling and an adjustable visible area |
| `UITableView` | Displays reusable rows |
| `UICollectionView` | Displays reusable grid or list items |
| `UIControl` | Receives control interactions |
| `UIView` | Provides custom visual and layout behavior |

Do not create a custom `UIView` when an existing UIKit control already solves the problem. Create one when multiple existing views need coordinated appearance or layout, or when custom drawing and layout are genuinely required.

## 3. Important Terminology

### Frame

`frame` is the view's position and size in the coordinate system of its superview.

```swift
view.frame = CGRect(x: 20, y: 40, width: 200, height: 100)
```

The `frame` is convenient for manual layout, but it is less important than `bounds`, constraints, and `layoutSubviews()` when using Auto Layout.

When a view has a transform, its frame is the transformed axis-aligned bounding box. Use `bounds` and `center` for transform-aware geometry work.

### Bounds

`bounds` defines the view's internal coordinate system.

```swift
print(view.bounds)
```

By default, bounds use the origin `(0, 0)` and the same width and height as the view.

Changing bounds origin does not move a view in its parent's coordinate system. It changes the coordinate origin used to draw and place the view's subviews.

Example:

```swift
scrollView.bounds.origin.y = 200
```

This scrolls the visible content of a scroll view. It does not move the scroll view to y = 200 in its parent.

### Center

`center` is the point at which the view is positioned in the superview's coordinate system:

```swift
view.center = CGPoint(x: 100, y: 100)
```

`center` also may have surprising behavior when combined with Auto Layout. Prefer constraints for normal screen layout.

### Alpha

`alpha` controls overall opacity:

```swift
view.alpha = 0.5
```

An alpha of `0` makes the view transparent, but it may still participate in layout and hit testing unless `isHidden` or `isUserInteractionEnabled` is also changed appropriately.

### isHidden

`isHidden` removes a view from normal drawing:

```swift
view.isHidden = true
```

It does not normally remove the view from layout constraints or from `subviews`. A hidden view may still consume layout space in custom layouts.

### clipsToBounds

`clipsToBounds` determines whether subview content outside a view's bounds is visible:

```swift
containerView.clipsToBounds = true
```

When it is `false`, subviews may draw outside their parent. This can be useful for shadows, but it can also show unintended visual overflow.

### Subview

A subview is a view contained in a parent view:

```swift
parentView.addSubview(childView)
```

Direct subviews appear in the order in which they are inserted. Later subviews normally draw above earlier subviews.

You can inspect the hierarchy:

```swift
print(parentView.subviews)
```

Subview order can be changed with:

```swift
parentView.bringSubviewToFront(childView)
parentView.sendSubviewToBack(childView)
```

### Layout Margins

Layout margins define inset spacing that the view's subviews can use:

```swift
view.layoutMargins.left
```

The `layoutMarginsGuide` is useful when content should follow UIKit's standard margin rules:

```swift
label.leadingAnchor.constraint(
    equalTo: view.layoutMarginsGuide.leadingAnchor
)
```

Safe areas and layout margins are not interchangeable. Use `safeAreaLayoutGuide` for system-provided notch, status-bar, and screen-edge protection.

## 4. UIView Versus UIViewController

| Type | Responsibility |
|---|---|
| `UIView` | Draws, lays out, clips, and presents visual content |
| `UIViewController` | Owns screen behavior, lifecycle, presentation, and view ownership |
| `UIResponder` | Participates in touch, keyboard, and event delivery |
| `NSObject` | Provides common Objective-C runtime object behavior |

`UIViewController.view` is itself a `UIView` that the controller owns.

Conceptually:

```text
UIViewController
  │
  └── owns and manages
        │
        v
      UIView
        ├── subview
        ├── subview
        └── subview
```

A view should normally perform presentation and layout. It should not make network requests or own application data.

A view controller should coordinate:

- Creating or updating the view.
- Handling button actions.
- Loading or receiving model data.
- Calling public methods on the view.

## 5. UIView Inheritance and Hierarchy

`UIView` directly or indirectly inherits from:

```text
NSObject
  └── UIResponder
        └── UIView
              ├── UILabel
              ├── UIControl
              │     └── UIButton
              ├── UIScrollView
              │     ├── UITableView
              │     └── UICollectionView
              └── UIImageView
```

This hierarchy explains one major UIKit design principle:

- `UIView` provides visual behavior.
- `UIControl` provides control state and target-action behavior.
- `UIButton` provides button-specific appearance and actions.
- `UIViewController` provides controller lifecycle rather than inheriting from `UIView`.

## 6. How UIView Layout Works

The normal layout process is:

```text
Constraint or frame changes
          |
          v
UIKit invalidates layout
          |
          v
setNeedsLayout()
          |
          v
layoutIfNeeded() if an immediate pass is requested
          |
          v
updateConstraints()
          |
          v
layoutSubviews()
          |
          v
Subviews receive their final frame
```

### Constraints

Constraints describe a relationship instead of a fixed location:

```swift
label.leadingAnchor.constraint(
    equalTo: containerView.leadingAnchor,
    constant: 16
).isActive = true
```

Auto Layout repeatedly evaluates constraints to produce the final frame.

### updateConstraints()

Override `updateConstraints()` when constraints must be added or changed dynamically.

Call `setNeedsUpdateConstraints()` rather than activating or updating constraints directly during layout.

### layoutSubviews()

Override `layoutSubviews()` for custom frame calculation or appearance that depends on the final size:

```swift
override func layoutSubviews() {
    super.layoutSubviews()

    layer.cornerRadius = bounds.height / 2
}
```

Do not perform expensive calculations or constraint changes inside every layout pass without a real reason.

### setNeedsLayout()

Call this when a view's layout must be recalculated on the next layout pass:

```swift
setNeedsLayout()
```

This is asynchronous and usually preferred for normal UI updates.

### layoutIfNeeded()

Use this to force pending layout work immediately:

```swift
layoutIfNeeded()
```

This is most useful before measuring layout or during a coordinated animation.

## 7. Coordinate Systems

Two views can have different coordinate systems.

```swift
let pointInContainer = containerView.convert(
    touchLocation,
    to: anotherView
)
```

To convert coordinates in or out of a view, use UIKit conversion methods:

```swift
convert(_:from:)
convert(_:to:)
convert(_:to:)
```

Never assume a point calculated for one view is directly valid in another view.

The `bounds` of a view is its internal coordinate system. The `frame` is in the superview's coordinate system.

## 8. Drawing and Rendering

UIKit uses the view hierarchy and Core Animation's compositing model to render content.

A custom view may:

- Use subviews and constraints.
- Change appearance properties.
- Override `draw(_:)` for custom Core Graphics drawing.
- Implement custom view methods for layout.
- Add `CALayer` properties for corner radii, borders, and shadows.

Prefer subviews for reusable controls and text. Prefer custom drawing only when subviews cannot efficiently represent the visual result.

The common `draw(_:)` pattern is:

```swift
override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else {
        return
    }

    context.setFillColor(UIColor.systemBlue.cgColor)
    context.fill(rect)
}
```

Call `setNeedsDisplay()` after an appearance value changes:

```swift
setNeedsDisplay()
```

Do not call `draw(_:)` directly.

## 9. Animation

Most simple UIView property changes can be animated:

```swift
UIView.animate(withDuration: 0.25) {
    demoView.alpha = 0.5
    demoView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
}
```

Use the system animation duration or a project-standard motion preference rather than arbitrary animation lengths.

For production UI, respect reduced-motion accessibility:

```swift
guard !UIAccessibility.isReduceMotionEnabled else {
    view.transform = .identity
    return
}
```

Common animatable properties include:

- `frame`
- `center`
- `bounds`
- `transform`
- `alpha`
- `backgroundColor`

Frame and transform have different behaviors. Animating transform may be preferable for movement or scaling after Auto Layout has established the final layout.

## 10. Practical Implementation

### What We Are Building

We will create a dedicated `UIView` demonstration that shows:

1. A custom root `UIView` subclass.
2. Parent and child subviews.
3. Auto Layout constraints.
4. Dynamic addition and removal of a subview.
5. Frame, bounds, and hierarchy inspection.
6. View animation.
7. `layoutSubviews()` and `setNeedsLayout()`.

The example will remain isolated in the 12_UIView topic folder.

### Proposed Folder Structure

```text
UIKitExperiment/
└── 01_Phase/
    └── 12_UIView/
        ├── UIView.md
        ├── Controllers/
        │   └── UIViewDemoViewController.swift
        └── Views/
            └── UIViewDemoView.swift
```

### Files to Create

| File | Responsibility |
|---|---|
| `Views/UIViewDemoView.swift` | Defines and lays out the custom view hierarchy |
| `Controllers/UIViewDemoViewController.swift` | Handles interactions and updates presentation state |

Do not put this demo implementation inside `SceneDelegate`.

The scene delegate should only assign `UIViewDemoViewController` as the root for launch testing.

## 11. Complete View Implementation

Create `Views/UIViewDemoView.swift`:

```swift
//
//  UIViewDemoView.swift
//  UIKitExperiment
//

import UIKit

final class UIViewDemoView: UIView {

    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "UIView Demonstration"
        label.font = .preferredFont(forTextStyle: .title1)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    let movingView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemTeal
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    let badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemOrange
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false

        let badgeLabel = UILabel()
        badgeLabel.text = "Subview"
        badgeLabel.textColor = .white
        badgeLabel.font = .preferredFont(forTextStyle: .caption1)
        badgeLabel.textAlignment = .center
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(badgeLabel)

        NSLayoutConstraint.activate([
            badgeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            badgeLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            badgeLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            badgeLabel.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4)
        ])

        return view
    }()

    let toggleSubviewButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Add / Remove Badge"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let moveButton: UIButton = {
        var configuration = UIButton.Configuration.tinted()
        configuration.title = "Move / Reset"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let fadeButton: UIButton = {
        var configuration = UIButton.Configuration.tinted()
        configuration.title = "Fade Moving View"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let statusTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.isScrollEnabled = true
        textView.font = .preferredFont(forTextStyle: .body)
        textView.backgroundColor = .tertiarySystemBackground
        textView.layer.cornerRadius = 12
        textView.textContainerInset = UIEdgeInsets(
            top: 16,
            left: 16,
            bottom: 16,
            right: 16
        )
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureView()
    }

    private func configureView() {
        backgroundColor = .systemBackground

        [
            titleLabel,
            containerView,
            toggleSubviewButton,
            moveButton,
            fadeButton,
            statusTextView
        ].forEach(addSubview)

        containerView.addSubview(movingView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: safeAreaLayoutGuide.topAnchor,
                constant: 24
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -20
            ),

            containerView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 24
            ),
            containerView.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),
            containerView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -20
            ),
            containerView.heightAnchor.constraint(equalToConstant: 220),

            movingView.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor,
                constant: 24
            ),
            movingView.topAnchor.constraint(
                equalTo: containerView.topAnchor,
                constant: 24
            ),
            movingView.widthAnchor.constraint(equalToConstant: 110),
            movingView.heightAnchor.constraint(equalToConstant: 110),

            toggleSubviewButton.topAnchor.constraint(
                equalTo: containerView.bottomAnchor,
                constant: 20
            ),
            toggleSubviewButton.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),

            moveButton.topAnchor.constraint(
                equalTo: toggleSubviewButton.topAnchor
            ),
            moveButton.leadingAnchor.constraint(
                equalTo: toggleSubviewButton.trailingAnchor,
                constant: 12
            ),
            moveButton.trailingAnchor.constraint(
                lessThanOrEqualTo: trailingAnchor,
                constant: -20
            ),

            fadeButton.topAnchor.constraint(
                equalTo: toggleSubviewButton.bottomAnchor,
                constant: 12
            ),
            fadeButton.centerXAnchor.constraint(equalTo: centerXAnchor),

            statusTextView.topAnchor.constraint(
                equalTo: fadeButton.bottomAnchor,
                constant: 20
            ),
            statusTextView.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),
            statusTextView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -20
            ),
            statusTextView.bottomAnchor.constraint(
                equalTo: safeAreaLayoutGuide.bottomAnchor,
                constant: -20
            )
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        containerView.layer.cornerRadius = 16
        movingView.layer.cornerRadius = 12
    }
}
```

Important code sections:

- The custom class inherits `UIView`.
- `containerView` is a parent for `movingView`.
- `movingView` and `badgeView` demonstrate standard subview composition.
- `clipsToBounds = true` keeps visual content inside the container.
- Auto Layout uses anchors rather than manual `frame` assignments.
- `layoutSubviews()` applies corner radii after UIKit establishes final bounds.

The view does not know how button actions are handled. The controller installs targets and owns interaction behavior.

## 12. Complete Controller Implementation

Create `Controllers/UIViewDemoViewController.swift`:

```swift
//
//  UIViewDemoViewController.swift
//  UIKitExperiment
//

import UIKit

final class UIViewDemoViewController: UIViewController {

    private let demoView = UIViewDemoView()
    private var isBadgeAttached = false
    private var isMoved = false

    override func loadView() {
        view = demoView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIView"
        configureActions()
        updateStatus()
    }

    private func configureActions() {
        demoView.toggleSubviewButton.addTarget(
            self,
            action: #selector(toggleBadge),
            for: .touchUpInside
        )

        demoView.moveButton.addTarget(
            self,
            action: #selector(moveMovingView),
            for: .touchUpInside
        )

        demoView.fadeButton.addTarget(
            self,
            action: #selector(toggleFade),
            for: .touchUpInside
        )
    }

    @objc private func toggleBadge() {
        if isBadgeAttached {
            demoView.badgeView.removeFromSuperview()
        } else {
            demoView.containerView.addSubview(demoView.badgeView)

            NSLayoutConstraint.activate([
                demoView.badgeView.trailingAnchor.constraint(
                    equalTo: demoView.containerView.trailingAnchor,
                    constant: -16
                ),
                demoView.badgeView.bottomAnchor.constraint(
                    equalTo: demoView.containerView.bottomAnchor,
                    constant: -16
                )
            ])
        }

        isBadgeAttached.toggle()
        updateStatus()
    }

    @objc private func moveMovingView() {
        isMoved.toggle()

        UIView.animate(withDuration: 0.25) {
            if self.isMoved {
                self.demoView.movingView.transform = CGAffineTransform(
                    translationX: 140,
                    y: 40
                )
            } else {
                self.demoView.movingView.transform = .identity
            }
        } completion: { _ in
            self.updateStatus()
        }
    }

    @objc private func toggleFade() {
        UIView.animate(withDuration: 0.25) {
            self.demoView.movingView.alpha =
                self.demoView.movingView.alpha == 1 ? 0.25 : 1
        } completion: { _ in
            self.updateStatus()
        }
    }

    private func updateStatus() {
        let containerFrame = demoView.containerView.frame
        let containerBounds = demoView.containerView.bounds
        let movingFrame = demoView.movingView.frame
        let movingTransform = demoView.movingView.transform

        let badgeState = isBadgeAttached
            ? "Badge attached as a containerView subview"
            : "Badge removed from the hierarchy"

        demoView.statusTextView.text = """
        \(badgeState)

        containerView.frame:
        \(String(format: "%.1f, %.1f, %.1f, %.1f",
                  containerFrame.minX,
                  containerFrame.minY,
                  containerFrame.width,
                  containerFrame.height))

        containerView.bounds:
        \(String(format: "%.1f, %.1f, %.1f, %.1f",
                  containerBounds.minX,
                  containerBounds.minY,
                  containerBounds.width,
                  containerBounds.height))

        movingView.frame:
        \(String(format: "%.1f, %.1f, %.1f, %.1f",
                  movingFrame.minX,
                  movingFrame.minY,
                  movingFrame.width,
                  movingFrame.height))

        movingView.alpha: \(String(format: "%.2f",
                                   demoView.movingView.alpha))
        movingView.transform: \(movingTransform)

        Direct subviews:
        \(demoView.containerView.subviews.map { type(of: $0) })
        """
    }
}
```

The controller uses `loadView()` because this demo intentionally uses a custom view as the controller's complete root view.

It does not create layout constraints. It only:

- Creates event actions.
- Changes hierarchy.
- Changes transform and alpha.
- Reads geometry.
- Updates text.

## 13. SceneDelegate Integration

For launch testing, modify `SceneDelegate.swift`:

```swift
guard let windowScene = scene as? UIWindowScene else {
    assertionFailure("Expected a UIWindowScene")
    return
}

let window = UIWindow(windowScene: windowScene)
window.rootViewController = UIViewDemoViewController()

self.window = window
window.makeKeyAndVisible()
```

Keep the existing `SceneDelegate` lifecycle methods unchanged.

This is the launch-test integration only. In a larger app, `UIViewDemoViewController` may instead be pushed from a menu or embedded in a navigation controller.

### ViewController or MainViewController Integration

If the project already shows `ViewController` or a future `MainViewController` as the launch root, present the demo minimally:

```swift
let viewController = UIViewDemoViewController()
navigationController?.pushViewController(viewController, animated: true)
```

Alternatively, for direct testing:

```swift
present(UIViewDemoViewController(), animated: true)
```

Do not move `UIViewDemoView` creation or layout into `ViewController`. The dedicated controller owns it.

## 14. Execution Flow

### 1. Application Launch

UIKit creates the scene and calls:

```text
SceneDelegate.scene(_:willConnectTo:options:)
```

The scene delegate creates `UIWindow`, assigns `UIViewDemoViewController` as root, and makes the window key and visible.

### 2. View Loading

The controller executes `loadView()`:

```text
UIViewDemoViewController.loadView()
  |
  v
view = UIViewDemoView()
```

Then `viewDidLoad()` installs button actions and updates status.

### 3. Layout

UIKit:

1. Adds the demo view to the window hierarchy.
2. Applies constraints.
3. Calculates final frames and bounds.
4. Calls `layoutSubviews()`.
5. Displays the final interface.

### 4. Button Interaction

#### Add / Remove Badge

```text
UIButton touch
  |
  v
toggleBadge()
  |
  v
addSubview(_:)/removeFromSuperview()
  |
  v
updateStatus()
```

#### Move / Reset

```text
UIButton touch
  |
  v
toggle CGAffineTransform
  |
  v
UIView.animate
  |
  v
movingView moves
  |
  v
completion updates status
```

#### Fade Moving View

```text
UIButton touch
  |
  v
animate alpha 1 -> 0.25 -> 1
  |
  v
completion updates status
```

## 15. Component Communication

```text
UIWindow
  |
  v
UIViewDemoViewController
  |
  | owns
  v
UIViewDemoView
  |
  ├── titleLabel
  ├── containerView
  │     └── movingView
  ├── toggleSubviewButton
  ├── moveButton
  ├── fadeButton
  └── statusTextView
```

Communication is deliberately narrow:

- The controller accesses public properties on the demo view.
- Buttons send target-action messages to the controller.
- The view owns layout and visual subviews.
- The controller performs hierarchy and animation behavior.

The badge's constraints are created in the controller in this example. In a reusable production view, this action could instead be implemented by the custom view because hierarchy belongs to its own layout responsibility.

## 16. How to Run and Verify

1. Create `Views/UIViewDemoView.swift`.
2. Create `Controllers/UIViewDemoViewController.swift`.
3. Add both Swift files to the `UIKitExperiment` target.
4. Set `UIViewDemoViewController()` as the launch root in `SceneDelegate.swift`.
5. Build and run on an iPhone simulator.
6. Confirm the title `UIView Demonstration` appears.
7. Confirm the teal moving view appears inside the gray container.
8. Tap **Add / Remove Badge**.
9. Confirm the orange badge appears and disappears.
10. Tap **Move / Reset**.
11. Confirm the teal view moves to the right and downward.
12. Tap **Fade Moving View**.
13. Confirm the teal view becomes translucent and becomes visible again.
14. Inspect the status text for frame, bounds, alpha, transform, and direct subviews.

If the layout is not visible:

- Confirm both files are in the active Xcode target.
- Confirm `SceneDelegate` references `UIViewDemoViewController`.
- Confirm `loadView()` assigns `demoView`.
- Confirm `translatesAutoresizingMaskIntoConstraints = false` is set on constrained views.
- Confirm every button and container view is added to the correct hierarchy.

## 17. Expected Output

The app should show:

- A centered title.
- A large rounded gray container.
- A teal rectangular view in the upper-left of the container.
- Three controls below the container.
- A text area showing geometry and hierarchy state.

Before the badge is added, the status should report:

```text
Badge removed from the hierarchy
```

After **Add / Remove Badge**, the status should list `UIView` and the badge `UIView` under `containerView.subviews`.

After **Move / Reset**, the status should show a changed transform.

After **Fade Moving View**, alpha should change between `1.00` and `0.25`.

## 18. Frame Versus Bounds

The following distinction is important:

| Property | Coordinate system |
|---|---|
| `frame` | Superview |
| `bounds` | The view itself |
| `center` | Superview |

In the demo:

- `containerView.frame` describes its position and size inside `UIViewDemoView`.
- `containerView.bounds` describes the container's internal drawing area.
- `movingView.frame` describes its location inside `containerView`.

Do not modify `bounds.origin` to position a normal subview. Use constraints or `frame`/`center` with the appropriate coordinate system.

## 19. UIView Drawing and Hit Testing

Every `UIView` can participate in hit testing.

UIKit walks the hierarchy in hit-test order:

```text
UIWindow
  |
  v
Root UIView
  |
  v
Container view
  |
  v
Deepest interactive subview
```

Hit testing uses:

- `hitTest(_:with:)`
- `point(inside:with:)`
- `isUserInteractionEnabled`
- `isHidden`
- `alpha`

A plain `UIView` is not interactive for controls unless interaction is enabled and touch methods or gesture recognizers are used.

Custom hit testing may be needed for an irregular shape or for larger touch targets:

```swift
override func hitTest(
    _ point: CGPoint,
    with event: UIEvent?
) -> UIView? {
    let expandedBounds = bounds.insetBy(dx: -20, dy: -20)

    if expandedBounds.contains(point) {
        return super.hitTest(point, with: event)
    }

    return nil
}
```

Do not make hit areas unrealistically large unless that improves accessibility and does not capture unrelated interactions.

## 20. Intrinsic Content Size

Some views provide an intrinsic size from their content:

- `UILabel`
- `UIButton`
- `UITextField`
- `UIImageView` with an image

Implement `intrinsicContentSize` for a custom view that has a naturally preferred size:

```swift
override var intrinsicContentSize: CGSize {
    CGSize(width: 120, height: 44)
}
```

Call `invalidateIntrinsicContentSize()` when content changes the preferred size:

```swift
invalidateIntrinsicContentSize()
```

Do not hard-code intrinsic dimensions if the view can calculate them reliably from text, fonts, or constraints.

## 21. View Lifecycle

`UIView` has layout and appearance callbacks, but it does not own an application screen lifecycle.

Important methods include:

| Method | Purpose |
|---|---|
| `init(frame:)` | Programmatic initialization |
| `init(coder:)` | Storyboard/XIB initialization |
| `layoutSubviews()` | Recalculate subview layout |
| `draw(_:)` | Custom drawing |
| `traitCollectionDidChange(_:)` | Respond to appearance or trait changes |
| `didMoveToSuperview()` | React to insertion into a hierarchy |
| `didMoveToWindow()` | React to visibility or window attachment |

Example:

```swift
override func didMoveToWindow() {
    super.didMoveToWindow()

    if window != nil {
        updateAppearance()
    }
}
```

Avoid creating network requests or starting timers in a view lifecycle method. Those behaviors belong to a controller, model, or service.

## 22. Trait Collection and Appearance

Views must update for changes such as:

- Light/dark mode.
- Dynamic Type.
- Accessibility size categories.
- Compact/regular size classes.
- Increased contrast.
- Right-to-left layout.

Modern systems use dynamic colors:

```swift
backgroundColor = .systemBackground
textColor = .label
```

Avoid hard-coding `UIColor.white` or `UIColor.black` unless the design explicitly requires a fixed appearance.

For layout changes, test both portrait and landscape and test at accessibility text sizes.

## 23. Common Mistakes

### 1. Putting All Layout and Logic in UIViewController

A controller may set up constraints, but a reusable custom view should own its own subviews and layout.

Keep responsibilities separated:

```text
Controller: actions and feature behavior
View: visual hierarchy and layout
Model: application data
```

### 2. Confusing Frame and Bounds

Wrong assumptions about coordinate systems cause incorrect positioning and hit testing.

Use `frame` in the parent coordinate system and `bounds` in the view's internal coordinate system.

### 3. Using Auto Layout and Frame Changes Together

This is unsafe:

```swift
label.frame = CGRect(x: 20, y: 20, width: 100, height: 40)
```

followed by conflicting constraints.

Choose one primary layout system.

For constraint-based views:

- Create constraints.
- Update constraint constants or activation state.
- Use `layoutIfNeeded()` if an immediate layout pass is required.

### 4. Forgetting to Disable TranslatesAutoresizingMaskIntoConstraints

Programmatically created views default to `translatesAutoresizingMaskIntoConstraints = true`.

Before activating custom constraints:

```swift
view.translatesAutoresizingMaskIntoConstraints = false
```

Otherwise, UIKit combines autoresizing masks with constraints and may produce ambiguous or conflicting layouts.

### 5. Adding the Wrong Constraint Priority

Using mandatory constraints for optional visual behavior can create conflicts.

Use lower priorities or content hugging/compression resistance appropriately instead of removing constraints that are required for the interface.

### 6. Heavy Work in layoutSubviews()

Do not:

- Create subviews on every layout pass.
- Add constraints on every layout pass.
- Perform network work or expensive animations in `layoutSubviews()`.

Create hierarchy once, then update values.

### 7. Drawing Without setNeedsDisplay()

Changing custom drawing properties does not always trigger a redraw.

After changing stored drawing values:

```swift
setNeedsDisplay()
```

### 8. Assuming a View Is Interactive

A plain `UIView` with no gesture or control behavior does not process button-like interactions.

Use:

- `UIButton` for actions.
- `UITapGestureRecognizer` for gesture behavior.
- A custom `UIControl` for reusable control state.
- Touch overrides only for low-level custom responder behavior.

### 9. Forgetting Hidden Views in Layout

`isHidden = true` removes visual drawing but may leave layout and constraints intact.

For constraints that should stop contributing, use conditional constraint activation or a container such as `UIStackView`.

### 10. Excessive Shadows

Shadows require offscreen rendering and should not be applied to hundreds of moving views.

For large scrollable lists, prefer:

- Borders.
- Backgrounds.
- Minimal shadows.
- `CALayer` rasterization only when profiling proves it is beneficial.

## 24. Real-World Production Use

### Custom Input Card

Use a custom `UIView` for a card containing:

- Title.
- Text field.
- Validation label.
- Input accessory.

The view manages layout. The view controller handles validation and submission.

### Graph or Chart

Use custom `UIView` drawing or a Core Graphics-backed view for a chart that is not well represented by existing controls.

The view receives a data value and redraws when that value changes.

### Reusable State Banner

Use a custom view with states:

- Loading.
- Success.
- Failure.

Expose a small update method rather than exposing all subview properties.

### Map or Video Overlay

Use a container view to coordinate floating controls over a map or video.

The parent clips or presents controls, while the controller handles interaction and state.

### UIStackView

Use `UIStackView` when views are arranged in a simple row or column and should react to hiding or adding subviews:

```swift
let stackView = UIStackView(arrangedSubviews: [
    titleLabel,
    subtitleLabel,
    actionButton
])

stackView.axis = .vertical
stackView.spacing = 12
```

`UIStackView` manages arranged subview spacing and distribution. It is often more maintainable than manually coordinating many frame changes.

## 25. When to Use UIView

Use `UIView` when:

- A screen needs coordinated visual grouping.
- Existing controls need composition.
- A custom layout or appearance is required.
- A reusable visual component has clear presentation responsibilities.
- Custom drawing is genuinely necessary.

Avoid creating a custom `UIView` when:

- An existing UIKit control already provides the behavior.
- The view would only wrap a controller's business logic.
- The view is only a duplicate of a standard layout.
- A full custom implementation increases maintenance for no user benefit.

## 26. Interview Perspective

### 1. What is UIView?

`UIView` is the base visual object in UIKit. It manages a rectangular area, subview hierarchy, drawing, layout, animation, appearance, and responder behavior.

### 2. What is the difference between frame and bounds?

`frame` is in the superview coordinate system and is commonly used for the view's position and size.

`bounds` is the view's internal coordinate system and determines how subviews and drawing coordinates are interpreted.

### 3. How does a view hierarchy work?

A parent view owns direct subviews. Subviews inherit coordinate, appearance, and presentation context from the hierarchy.

Removing a subview detaches it and removes it from its parent's `subviews` array.

### 4. What happens during layout?

UIKit evaluates constraints or uses manual layout, invalidates layout, calls layout passes, then invokes `layoutSubviews()` so views can perform final custom layout.

### 5. What is the difference between addSubview and adding it to a UIStackView?

`addSubview(_:)` establishes a normal view hierarchy.

`UIStackView.addArrangedSubview(_:)` both establishes hierarchy and asks the stack to manage position, spacing, and distribution.

### 6. How do you respond to dark mode?

Use semantic and dynamic colors and system appearance APIs. Update custom properties when traits change.

## 27. Independent Practice

Add a **Bring Moving View to Front** button to the implementation.

The expected behavior:

1. Add the orange badge to the container.
2. Position the teal moving view over the badge.
3. Add a new button or gesture that calls `bringSubviewToFront(_:)`.
4. When tapped, the teal view should appear above the orange badge.
5. Add a second action that calls `sendSubviewToBack(_:)`.
6. Update the status text to describe which subview is in front.

Do not give away the complete solution now.

Complete this modification independently. When you show your attempt, explain:

- Which view is the parent.
- Which method changes subview order.
- How you update the status text.
- Whether constraints or frame positioning are being affected.