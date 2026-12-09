# Phase 1 - UIKit Fundamentals

# 14. UIControl

## 1. What Is UIControl?

`UIControl` is the base class for UIKit components that communicate user interaction through control events.

In simple English:

> A `UIControl` represents an interactive element that reports an interaction state and sends actions when the state changes.

Examples include:

```text
UIButton
UISwitch
UISlider
UITextField
UISegmentedControl
UIDatePicker
UIPageControl
UIStepper
```

These controls share behavior that is not specific to one visual component:

1. They can be enabled or disabled.
2. They can be selected or highlighted.
3. They can report a value or a user choice.
4. They participate in the responder chain.
5. They support target-action communication.
6. They can enable or disable user interaction independently from their parent view.

`UIControl` solves the problem of translating touch or system interaction into application-level events while keeping the event API consistent across many control types.

For example, UIKit handles all of the touch details for a button. The application does not need to implement hit testing, touch tracking, or gesture recognition merely to react to a button press.

The usual communication pattern is:

```text
User interaction
  -> UIControl tracks the interaction
  -> UIControl updates enabled, highlighted, selected, or value state
  -> UIControl sends a control event
  -> Target-action code runs
  -> View or model state changes
  -> Interface updates
```

## 2. Why UIControl Exists

Before UIKit notifies application code, a control must answer several questions:

- Did the touch begin inside the control?
- Did the finger leave and later return?
- Should the control continue tracking the touch?
- Did the interaction complete?
- Was the interaction cancelled?
- Which control event should be sent?

For different controls, the answers differ:

- A `UIButton` normally sends `.touchUpInside` after a completed press.
- A `UISlider` sends `.valueChanged` repeatedly while the thumb moves.
- A `UISwitch` sends `.valueChanged` after changing state.
- A `UITextField` sends editing events as the text changes.
- A `UIDatePicker` sends `.valueChanged` when the selected date changes.

`UIControl` provides the common state and target-action infrastructure. Subclasses specialize touch behavior and visual rendering.

Do not add a gesture recognizer to a standard control unless there is a genuine reason the control's existing events are insufficient.

## 3. Important Terminology

### Control State

Control state is represented by `UIControl.State`:

| State | Meaning |
|---|---|
| `.normal` | The normal, usable state |
| `.highlighted` | The control is currently being touched or emphasized |
| `.disabled` | The control cannot receive or execute interaction |
| `.selected` | The control represents a selected choice |
| `.focused` | The control has system focus |

States can be combined. For example, a control can be both `.selected` and `.disabled`.

Common properties derive from the state:

```swift
control.isEnabled
control.isSelected
control.isHighlighted
```

Setting `isEnabled = false` disables interaction and usually changes the control's default appearance.

Do not use a control state as permanent application domain state. Keep the domain state in the model or controller and use control state only to represent the control's presentation.

### Control Event

A control event describes an interaction category:

| Event | Typical use |
|---|---|
| `.touchDown` | First touch enters the control |
| `.touchUpInside` | Touch ends inside the control |
| `.touchUpOutside` | Touch ends outside the control |
| `.touchDragInside` | Touch moves inside the control |
| `.touchDragOutside` | Touch moves outside the control |
| `.valueChanged` | Control value or selection changes |
| `.editingChanged` | Text changed in an editable control |
| `.editingDidBegin` | Editing started |
| `.editingDidEnd` | Editing ended |

`UIControl.Event` is an `OptionSet`, so you can subscribe to multiple events:

```swift
slider.addTarget(
    self,
    action: #selector(sliderChanged),
    for: [.touchDown, .valueChanged]
)
```

Target-action is usually sufficient for standard controls.

### Target-Action

Target-action connects a control event to a method:

```swift
button.addTarget(
    self,
    action: #selector(didTapButton),
    for: .touchUpInside
)
```

The target is retained according to UIKit's target-action behavior. Before deinitializing a controller, remove custom targets if using non-UIKit closure APIs or custom long-lived stores. For normal controller wiring, UIKit keeps the target relationship through the control lifecycle.

The action method can use one of several forms:

```swift
@objc private func noArguments()

@objc private func sender(_ sender: UIControl)

@objc private func sender(_ sender: UIControl, event: UIEvent)
```

Use the smallest signature needed. Passing `sender` is useful when one method handles several controls.

### Enabled

`isEnabled` controls whether the control accepts interaction:

```swift
submitButton.isEnabled = hasValidInput
```

This affects the control's state and appearance. It does not hide the control or remove it from layout.

Do not use `isEnabled` as the only validation mechanism for security-critical operations. Validate the actual operation in application logic too.

### Selected and Highlighted

`isSelected` represents persistent selection:

```swift
optionButton.isSelected = isFavorite
```

`isHighlighted` represents temporary visual emphasis, usually from touch or focus.

These properties are not interchangeable:

| Property | Meaning |
|---|---|
| `isSelected` | Persistent control choice |
| `isHighlighted` | Temporary user interaction emphasis |

### Tracking

Tracking is the control's process of receiving a touch and deciding whether it should continue tracking:

```text
beginTracking
  -> continueTracking, possibly repeatedly
  -> endTracking or cancelTracking
```

A custom `UIControl` subclass can override these methods to implement dragging, tapping, or a custom value range.

Standard controls already implement tracking correctly. Build a custom `UIControl` only when no existing UIKit control represents the interaction.

## 4. UIControl Inheritance Hierarchy

The relevant hierarchy is:

```text
NSObject
  -> UIResponder
    -> UIView
      -> UIControl
        -> UIButton
        -> UISwitch
        -> UISlider
        -> UISegmentedControl
        -> UITextField
        -> UIDatePicker
        -> UIPageControl
        -> UIStepper
```

All controls inherit `UIView` behavior. They also have control events and control states. This means controls support normal view layout, transforms, animation, hit testing, and the responder hierarchy.

It is therefore possible to animate a control as a view:

```swift
UIView.animate(withDuration: 0.2) {
    button.alpha = 0.5
}
```

But control interaction remains a control concern. Use control events rather than adding gesture recognizers to interpret normal button, switch, slider, or stepper interaction.

## 5. Common UIControl Subclasses

| Control | Common event | Typical use |
|---|---|---|
| `UIButton` | `.touchUpInside`, `.touchDown` | Commit an action |
| `UISwitch` | `.valueChanged` | Toggle a boolean setting |
| `UISlider` | `.valueChanged` | Choose a continuous value |
| `UIStepper` | `.valueChanged` | Increase or decrease a numeric value |
| `UISegmentedControl` | `.valueChanged` | Choose one of a small set |
| `UITextField` | `.editingChanged` | Enter editable text |
| `UIDatePicker` | `.valueChanged` | Choose date or time |
| `UIPageControl` | `.valueChanged` | Change or communicate a page position |

Choose a control based on the interaction model, not merely appearance:

- Use `UISwitch` for an immediate on/off setting.
- Use `UISegmentedControl` for a few equally important choices.
- Use `UIPickerView` or `UIDatePicker` for structured selection.
- Use `UIButton` for an action.
- Use `UISlider` for an approximate continuous value.
- Use `UIStepper` for precise, bounded increments.

## 6. UIControl Versus UIGestureRecognizer

`UIControl` and `UIGestureRecognizer` are both interaction mechanisms, but they solve different problems.

| Mechanism | Use for |
|---|---|
| `UIControl` | Standard interactive controls and value state |
| `UIGestureRecognizer` | Gestures on a view, such as pan, pinch, tap, or swipe |

Do not attach a tap gesture recognizer to a `UIButton` as the primary action mechanism. The button already handles tracking, accessibility, disabled state, touch state, and `.touchUpInside`.

Gesture recognizers are appropriate for custom gesture behavior on a plain view or for adding gestures that are not represented by standard controls.

## 7. Practical Implementation

### What We Are Building

We will create a dedicated `UIControl` demonstration that shows:

1. Standard `UIButton`, `UISwitch`, `UISlider`, `UIStepper`, and `UIPageControl` interactions.
2. Target-action wiring.
3. `.valueChanged` and `.touchUpInside`.
4. Enabled and selected control states.
5. A custom `UIControl` subclass used as a five-position rating control.
6. Correct controller-to-view responsibilities.

The implementation remains isolated in the `14_UIControl` topic folder.

### Proposed Folder Structure

```text
UIKitExperiment/
└── 01_Phase/
    └── 14_UIControl/
        ├── UIControl.md
        ├── Controllers/
        │   └── UIControlDemoViewController.swift
        └── Views/
            ├── UIControlDemoView.swift
            └── RatingControl.swift
```

### Files to Create

| File | Responsibility |
|---|---|
| `Views/UIControlDemoView.swift` | Creates the demo controls and layout |
| `Views/RatingControl.swift` | Implements a custom five-position `UIControl` |
| `Controllers/UIControlDemoViewController.swift` | Wires targets and coordinates application state |

Do not create these files outside this dedicated folder.

## 8. Custom UIControl Implementation

Create `Views/RatingControl.swift`:

```swift
//
//  RatingControl.swift
//  UIKitExperiment
//

import UIKit

final class RatingControl: UIControl {

    var rating = 0 {
        didSet {
            rating = min(max(rating, 0), 5)
            if oldValue != rating {
                setNeedsDisplay()
            }
        }
    }

    override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1.0 : 0.45
            setNeedsDisplay()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    private func configure() {
        backgroundColor = .clear
        isAccessibilityElement = true
        accessibilityTraits = .adjustable
        accessibilityLabel = "Rating"
        updateAccessibilityValue()
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: 190, height: 44)
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else {
            return
        }

        let segmentWidth = rect.width / 5
        let starRect = CGRect(
            x: 0,
            y: 0,
            width: segmentWidth,
            height: rect.height
        )

        for position in 1...5 {
            let symbol = position <= rating ? "★" : "☆"
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28, weight: .semibold),
                .foregroundColor: position <= rating
                    ? UIColor.systemOrange
                    : UIColor.tertiaryLabel
            ]

            let rectForPosition = starRect.offsetBy(
                dx: CGFloat(position - 1) * segmentWidth,
                dy: 0
            )

            symbol.draw(
                in: rectForPosition,
                withAttributes: attributes
            )
        }

        context.setShouldAntialias(true)
    }

    override func beginTracking(
        _ touch: UITouch,
        with event: UIEvent?
    ) -> Bool {
        updateRating(for: touch)
        return isEnabled
    }

    override func continueTracking(
        _ touch: UITouch,
        with event: UIEvent?
    ) -> Bool {
        updateRating(for: touch)
        return isEnabled
    }

    override func endTracking(
        _ touch: UITouch?,
        with event: UIEvent?
    ) {
        if let touch {
            updateRating(for: touch)
        }
        sendActions(for: .valueChanged)
        super.endTracking(touch, with: event)
    }

    override func cancelTracking(
        with event: UIEvent?
    ) {
        super.cancelTracking(with: event)
    }

    private func updateRating(for touch: UITouch) {
        let location = touch.location(in: self)
        let rawRating = Int((location.x / bounds.width * 5).rounded(.up))
        let newRating = min(max(rawRating, 0), 5)

        if rating != newRating {
            rating = newRating
            sendActions(for: .valueChanged)
            updateAccessibilityValue()
        }
    }

    private func updateAccessibilityValue() {
        accessibilityValue = "\(rating) out of 5"
    }

    override func accessibilityIncrement() {
        rating = min(rating + 1, 5)
        sendActions(for: .valueChanged)
        updateAccessibilityValue()
    }

    override func accessibilityDecrement() {
        rating = max(rating - 1, 0)
        sendActions(for: .valueChanged)
        updateAccessibilityValue()
    }
}
```

The custom control owns:

- Rating value.
- Touch-to-rating conversion.
- Drawing.
- `.valueChanged` events.
- Accessibility adjustment.

It does not load data or present another screen. The controller owns application behavior.

## 9. Complete Demo View

Create `Views/UIControlDemoView.swift`:

```swift
//
//  UIControlDemoView.swift
//  UIKitExperiment
//

import UIKit

final class UIControlDemoView: UIView {

    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "UIControl Demonstration"
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .title1)
        label.adjustsFontForContentSizeCategory = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let actionButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Run Action"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let notificationsSwitch: UISwitch = {
        let control = UISwitch()
        control.isOn = true
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    let switchLabel: UILabel = {
        let label = UILabel()
        label.text = "Notifications"
        label.font = .preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let slider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0
        slider.maximumValue = 100
        slider.value = 50
        slider.translatesAutoresizingMaskIntoConstraints = false
        return slider
    }()

    let sliderLabel: UILabel = {
        let label = UILabel()
        label.text = "Volume: 50"
        label.font = .preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let stepper: UIStepper = {
        let stepper = UIStepper()
        stepper.minimumValue = 0
        stepper.maximumValue = 10
        stepper.stepValue = 1
        stepper.value = 3
        stepper.translatesAutoresizingMaskIntoConstraints = false
        return stepper
    }()

    let stepperLabel: UILabel = {
        let label = UILabel()
        label.text = "Items: 3"
        label.font = .preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let pageControl: UIPageControl = {
        let control = UIPageControl()
        control.numberOfPages = 4
        control.currentPage = 0
        control.pageIndicatorTintColor = .tertiaryLabel
        control.currentPageIndicatorTintColor = .systemBlue
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    let ratingControl: RatingControl = {
        let control = RatingControl()
        control.rating = 3
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    let ratingLabel: UILabel = {
        let label = UILabel()
        label.text = "Rating: 3"
        label.font = .preferredFont(forTextStyle: .headline)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let statusLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .body)
        label.backgroundColor = .secondarySystemBackground
        label.layer.cornerRadius = 12
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureView() {
        backgroundColor = .systemBackground

        [
            titleLabel,
            actionButton,
            notificationsSwitch,
            switchLabel,
            slider,
            sliderLabel,
            stepper,
            stepperLabel,
            pageControl,
            ratingControl,
            ratingLabel,
            statusLabel
        ].forEach(addSubview)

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

            actionButton.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 24
            ),
            actionButton.centerXAnchor.constraint(equalTo: centerXAnchor),

            switchLabel.topAnchor.constraint(
                equalTo: actionButton.bottomAnchor,
                constant: 28
            ),
            switchLabel.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),

            notificationsSwitch.centerYAnchor.constraint(
                equalTo: switchLabel.centerYAnchor
            ),
            notificationsSwitch.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),

            sliderLabel.topAnchor.constraint(
                equalTo: switchLabel.bottomAnchor,
                constant: 28
            ),
            sliderLabel.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),

            slider.topAnchor.constraint(
                equalTo: sliderLabel.bottomAnchor,
                constant: 12
            ),
            slider.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),
            slider.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),

            stepperLabel.topAnchor.constraint(
                equalTo: slider.bottomAnchor,
                constant: 24
            ),
            stepperLabel.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),

            stepper.centerYAnchor.constraint(
                equalTo: stepperLabel.centerYAnchor
            ),
            stepper.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),

            pageControl.topAnchor.constraint(
                equalTo: stepperLabel.bottomAnchor,
                constant: 24
            ),
            pageControl.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),
            pageControl.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),

            ratingLabel.topAnchor.constraint(
                equalTo: pageControl.bottomAnchor,
                constant: 24
            ),
            ratingLabel.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),

            ratingControl.centerYAnchor.constraint(
                equalTo: ratingLabel.centerYAnchor
            ),
            ratingControl.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),
            ratingControl.widthAnchor.constraint(equalToConstant: 190),
            ratingControl.heightAnchor.constraint(equalToConstant: 44),

            statusLabel.topAnchor.constraint(
                equalTo: ratingControl.bottomAnchor,
                constant: 24
            ),
            statusLabel.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: 20
            ),
            statusLabel.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -20
            ),
            statusLabel.bottomAnchor.constraint(
                lessThanOrEqualTo: safeAreaLayoutGuide.bottomAnchor,
                constant: -20
            )
        ])
    }

    func updateStatus(_ text: String) {
        statusLabel.text = text
    }
}
```

The view owns layout and visual controls. It exposes controls to the controller but does not decide domain behavior.

## 10. Complete Controller Implementation

Create `Controllers/UIControlDemoViewController.swift`:

```swift
//
//  UIControlDemoViewController.swift
//  UIKitExperiment
//

import UIKit

final class UIControlDemoViewController: UIViewController {

    private let demoView = UIControlDemoView()
    private var actionCount = 0

    override func loadView() {
        view = demoView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIControl"
        configureActions()
        updateStatus("Ready")
    }

    private func configureActions() {
        demoView.actionButton.addTarget(
            self,
            action: #selector(runAction),
            for: .touchUpInside
        )

        demoView.notificationsSwitch.addTarget(
            self,
            action: #selector(notificationSwitchChanged),
            for: .valueChanged
        )

        demoView.slider.addTarget(
            self,
            action: #selector(sliderChanged),
            for: .valueChanged
        )

        demoView.stepper.addTarget(
            self,
            action: #selector(stepperChanged),
            for: .valueChanged
        )

        demoView.pageControl.addTarget(
            self,
            action: #selector(pageChanged),
            for: .valueChanged
        )

        demoView.ratingControl.addTarget(
            self,
            action: #selector(ratingChanged),
            for: .valueChanged
        )
    }

    @objc private func runAction() {
        actionCount += 1
        demoView.actionButton.isSelected.toggle()
        updateStatus("""
        Button action completed
        Action count: \(actionCount)
        Button selected: \(demoView.actionButton.isSelected)
        """)
    }

    @objc private func notificationSwitchChanged(
        _ sender: UISwitch
    ) {
        updateStatus("""
        Notifications: \(sender.isOn ? "On" : "Off")
        Slider: \(Int(demoView.slider.value))
        Items: \(Int(demoView.stepper.value))
        Page: \(demoView.pageControl.currentPage + 1)
        """)
    }

    @objc private func sliderChanged(_ sender: UISlider) {
        let value = Int(sender.value)
        demoView.sliderLabel.text = "Volume: \(value)"
        demoView.actionButton.isEnabled = value > 0

        updateStatus("""
        Slider value: \(value)
        Button enabled: \(demoView.actionButton.isEnabled)
        """)
    }

    @objc private func stepperChanged(_ sender: UIStepper) {
        let value = Int(sender.value)
        demoView.stepperLabel.text = "Items: \(value)"

        updateStatus("""
        Stepper value: \(value)
        Range: \(Int(sender.minimumValue) ... Int(sender.maximumValue))
        """)
    }

    @objc private func pageChanged(_ sender: UIPageControl) {
        updateStatus("""
        Selected page: \(sender.currentPage + 1)
        Total pages: \(sender.numberOfPages)
        """)
    }

    @objc private func ratingChanged(_ sender: RatingControl) {
        demoView.ratingLabel.text = "Rating: \(sender.rating)"
        updateStatus("""
        Rating: \(sender.rating) out of 5
        Control enabled: \(sender.isEnabled)
        """)
    }

    private func updateStatus(_ text: String) {
        demoView.updateStatus(text)
    }
}
```

The controller:

- Wires control events.
- Reads control values.
- Updates labels and enabled state.
- Keeps application state in `actionCount`.

It does not implement touch tracking or custom control drawing.

## 11. Main Entry-Point Integration

This project configures the application window in `SceneDelegate.swift`. The existing `ViewController.swift` is not necessarily the active root because `SceneDelegate` sets the root controller directly.

After creating the three UIControl files, change the active root in `SceneDelegate.swift`:

```swift
let rootViewController = UIControlDemoViewController()
window.rootViewController = rootViewController
```

The complete relevant section becomes:

```swift
guard let windowScene = (scene as? UIWindowScene) else {
    return
}

let window = UIWindow(windowScene: windowScene)
let rootViewController = UIControlDemoViewController()

window.rootViewController = rootViewController
self.window = window
window.makeKeyAndVisible()
```

If Xcode reports that the new files are missing, add them to the `UIKitExperiment` application target using **File > Add Files to...**.

The project is programmatic in this area: it creates a `UIWindow` for an `UIWindowScene` and assigns a view controller as the root. There is no need to change `ViewController.swift` for this demo.

## 12. Application Launch Flow

1. `SceneDelegate.scene(_:willConnectTo:options:)` creates the window scene.
2. It creates `UIWindow`.
3. It creates `UIControlDemoViewController`.
4. UIKit loads the controller's root view.
5. `loadView()` assigns `UIControlDemoView` to `view`.
6. `viewDidLoad()` wires target-action callbacks and updates initial text.
7. The window becomes key and visible.
8. UIKit lays out the custom view using Auto Layout.

## 13. Interaction Flow

Example for a switch:

```text
User toggles UISwitch
  -> UISwitch updates isOn
  -> UISwitch sends .valueChanged
  -> notificationSwitchChanged(_:) executes
  -> Controller reads sender.isOn
  -> Status label updates
```

Example for the custom rating control:

```text
User touches RatingControl
  -> beginTracking(_:with:)
  -> continueTracking(_:with:) while touch moves
  -> UIControl state and rating update
  -> .valueChanged is sent for every actual rating change
  -> endTracking(_:with:) sends the final .valueChanged
  -> ratingChanged(_:) updates the label and status
```

The custom control sends `.valueChanged` during tracking and once at final tracking end. In production code, this can be debounced or limited to end tracking if only the final value matters. The demo keeps both behaviors visible for learning.

## 14. Component Communication

```text
UIWindow
  -> UIControlDemoViewController
      -> UIControlDemoView
          -> UIButton
          -> UISwitch
          -> UISlider
          -> UIStepper
          -> UIPageControl
          -> RatingControl
      -> Target-action callbacks
```

The view creates and lays out controls.

The controller wires interactions and coordinates state.

The custom control translates touch positions into rating state.

No component performs the unrelated responsibility of another component.

## 15. Expected Output

After running the implementation:

1. The demo title appears at the top.
2. A filled "Run Action" button appears.
3. A notifications switch is initially on.
4. The slider starts at 50.
5. The stepper starts at 3.
6. The page control shows 4 pages with page 1 selected.
7. The rating control shows 3 filled stars.
8. Tapping the button increments its action count.
9. Moving the slider changes its label and disables the action button when the slider reaches 0.
10. Changing the stepper updates the item count.
11. Changing the page control updates the status text.
12. Tapping or dragging across the rating control changes the selected star count.

If a control does not respond:

1. Check that `addTarget(_:action:for:)` was called.
2. Check that the action uses `@objc`.
3. Check that the target method is private if Swift syntax permits the Objective-C selector.
4. Check that the control is enabled.
5. Check that `.valueChanged` is used for value controls instead of `.touchUpInside`.

## 16. Common UIControl Mistakes

### Using `.touchUpInside` for a Switch or Slider

`UISwitch` and `UISlider` usually report `.valueChanged`. Their touch location or state is not the primary action event.

### Forgetting `@objc`

Target-action methods use Objective-C selector compatibility:

```swift
@objc private func sliderChanged(_ sender: UISlider)
```

### Creating a Control Without Auto Layout

Every control in the demo uses `translatesAutoresizingMaskIntoConstraints = false` and constraints.

### Keeping Domain State in Control State

Control state is presentation-oriented. `isSelected` should describe a control choice, but persistent account or settings state belongs in a model or controller state variable.

### Disabling a Control Instead of Validating

Disabling prevents normal interaction but does not replace domain validation. Always validate values before saving or sending them.

### Subclassing UIControl for an Existing Interaction

Do not reimplement a button, switch, or slider unless the existing control genuinely cannot represent the interaction.

### Sending `.valueChanged` for the Wrong Reason

Send `.valueChanged` only when the control's value or selection actually changes. Do not send it when merely updating text or status labels.

## 17. Memory and Target-Action Considerations

The target-action pattern commonly uses the controller as the target. Avoid adding a target that outlives the controller without a clear ownership and removal policy.

For normal UIKit target-action:

```swift
control.addTarget(self, action: #selector(method), for: .valueChanged)
```

The relationship is local to the control and action registration.

If using closure-based action APIs or custom observation, capture `[weak self]` when the closure or observer may outlive the controller:

```swift
[weak self] control in
    self?.handle(control)
```

Do not use weak capture indiscriminately with ordinary synchronous target-action methods. Use it where a custom closure could create a longer-lived ownership cycle.

## 18. Accessibility

All controls used by real users should expose meaningful accessibility behavior:

- `UIButton` exposes a title and action automatically.
- `UISwitch` exposes on/off state automatically.
- `UISlider` exposes adjustable values automatically.
- `UIStepper` exposes increment and decrement behavior automatically.
- Custom controls must implement accessibility labels, traits, values, increment, and decrement behavior.

The `RatingControl` example implements `.adjustable` and accessibility increment/decrement. This allows VoiceOver to understand and modify the value rather than treating the control as an unlabeled drawing.

Do not put only text inside a custom control and forget accessibility state.

## 19. Modern Swift and UIKit Practices

For this topic:

- Use UIButton configurations instead of legacy text and image setup when configurations solve the problem.
- Use type-safe target methods with `UIControl` subclasses as sender parameters.
- Use Auto Layout constraints.
- Use `@objc` only for target-action methods, not for unrelated modern Swift code.
- Keep custom touch tracking inside `UIControl`.
- Keep layout in the custom view.
- Keep state coordination in the controller.
- Send control events only for real control changes.

Avoid subclassing `UIControl` for every custom visual element. Subclass it when the element has its own control state and interaction semantics.

## 20. Industry Perspective

### Real-World Use Cases

`UIControl` patterns appear in:

- Settings screens with switches.
- Media playback volume controls.
- Quantity selectors.
- Filter and sorting forms.
- Star or emoji rating interfaces.
- Date and time forms.
- Onboarding page indicators.
- Custom segmented controls.
- Live value-adjustment interfaces.

### When to Use UIControl

Use a standard `UIControl` subclass when:

- UIKit already provides the interaction.
- The control needs standard enabled and selected states.
- Accessibility support is important.
- The interaction produces one of UIKit's standard control events.

Build a custom `UIControl` when:

- The interaction is genuinely specialized.
- Touch tracking belongs inside the component.
- The control has a repeatable state machine.
- The control can expose a clear value or action.

Avoid custom controls when:

- A standard control can be configured.
- Custom drawing is only a visual restyle.
- A gesture recognizer would actually describe the interaction better.

### Common Junior Mistakes

1. Overriding `touchesBegan` or `touchesEnded` in a plain `UIView` for a standard button.
2. Using a tap gesture instead of `UIButton`.
3. Updating application state from drawing code.
4. Sending `.valueChanged` from a setter without separating external updates from user updates.
5. Forgetting that a disabled control will not execute normal target-action interaction.
6. Forgetting accessibility.
7. Treating `.selected` and `.highlighted` as permanent application state.

### Maintainability

Keep custom controls small and clear:

- A custom control owns a visual value and touch model.
- It does not know which screen or service consumes that value.
- It sends standard or documented custom events.
- The controller decides how to react.

This separation makes controls reusable across screens and testable independently.

## 21. Interview Questions

### What is UIControl?

`UIControl` is a subclass of `UIView` that provides control states and target-action event dispatch for interactive UIKit components.

### What is the difference between UIControl and UIView?

A `UIView` displays and lays out visual content. A `UIControl` also represents interactive control states and sends control events.

### When should I use `.valueChanged`?

Use `.valueChanged` for controls whose value or selection changes, such as switches, sliders, steppers, segmented controls, date pickers, page controls, and custom value controls.

### How does target-action work?

UIKit tracks the control interaction and calls the registered target method for matching control events.

### How do custom UIControls track touches?

Subclass `UIControl` and override tracking methods such as `beginTracking(_:with:)`, `continueTracking(_:with:)`, `endTracking(_:with:)`, and `cancelTracking(with:)` as appropriate.

### Why use UIControl instead of a gesture recognizer?

Use `UIControl` for standard interactive components and value behavior. Use gesture recognizers for custom gestures or gesture behavior on general views.

## 22. Independent Practice

Make the following modification to the implementation:

1. Add a `UISegmentedControl` with three choices: "Low", "Medium", "High".
2. Place it below the page control.
3. Wire its `.valueChanged` event to the controller.
4. Update the status label with the selected title.
5. Adjust the rating control layout if needed so constraints remain valid.

Expected result:

- The segmented control appears in the demo.
- Selecting an option updates the status immediately.
- The existing slider, switch, stepper, page control, button, and rating interactions continue to work.
- The application does not overlap or clip the controls on a standard iPhone screen.

Wait for the attempt before requesting the implementation solution.