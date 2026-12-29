# OneClik

In-app bug and feedback reporting for iOS apps. Add OneClik to your app and get
shake-to-report, automatic screenshot capture, console log capture, network
activity logging, device and app-state details, and submission to the OneClik
backend, with optional AI-generated bug descriptions.

## Requirements

| Requirement | Minimum |
|---|---|
| iOS deployment target | iOS 15.0 |
| Swift tools version | 5.9 |
| Xcode | 15 or later |
| Distribution | Swift Package Manager (prebuilt binary `.xcframework`) |

OneClik supports iPhone and iPad devices, and simulators on both Apple Silicon
and Intel Macs.

## Installation

### Xcode

1. Go to **File → Add Package Dependencies…**
2. Enter the repository URL:
   ```
   https://github.com/Oneclikapp/OneClik_IOS_libraries/
   ```
3. Set the dependency rule to **Up to Next Major Version** from **1.0.0**.
4. Add the `OneClik` library to your app target.

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/Oneclikapp/OneClik_IOS_libraries/", from: "1.0.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [
            .product(name: "OneClik", package: "OneClik_IOS_libraries")
        ]
    )
]
```

## Getting Started

### 1. Get your credentials

You need a **Project ID** and a **Workspace Key** from your OneClik dashboard.

### 2. Initialize the SDK

Call `initialize(config:)` **once**, as early as possible in your app's
lifecycle.

**SwiftUI**

```swift
import SwiftUI
import OneClik

@main
struct YourApp: App {
    init() {
        BugReporter.shared.initialize(
            config: BugReporterConfig(
                isProduction: true,
                projectId: "YOUR_PROJECT_ID",
                wsKey: "YOUR_WORKSPACE_KEY"
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

**UIKit**

```swift
import UIKit
import OneClik

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        BugReporter.shared.initialize(
            config: BugReporterConfig(
                isProduction: true,
                projectId: "YOUR_PROJECT_ID",
                wsKey: "YOUR_WORKSPACE_KEY"
            )
        )
        return true
    }
}
```

That's it. Users can now shake their device to report a bug.

### 3. Present the report screen manually (optional)

Open the report screen from your own button or menu item:

```swift
BugReporter.shared.show()
```

Unlike the shake gesture, `show()` does not check your account's usage before
opening the screen.

### 4. Name your screens (recommended)

OneClik detects screen names automatically, but naming them yourself makes
reports more accurate.

In SwiftUI, use the `.bugReporterScreen(_:)` modifier:

```swift
struct SettingsView: View {
    var body: some View {
        Form {
            // ...
        }
        .bugReporterScreen("Settings")
    }
}
```

In UIKit, call `recordScreen(_:)` from `viewDidAppear`:

```swift
override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    BugReporter.shared.recordScreen("Settings")
}
```

### 5. Add custom log messages (optional)

```swift
BugReporter.shared.log("User tapped checkout", level: .info)
```

Available levels: `.verbose`, `.log` (default), `.info`, `.warn`, `.error`.

## What OneClik Collects

Data is held in memory and is sent only after the user agrees to the prompt on
the report screen.

| Data | Details |
|---|---|
| Screenshot | The app's current screen when the report is opened. If AI summaries are available on your plan, it is uploaded to generate a description as soon as the user taps **Agree & Continue**, before they send the report. |
| Console logs | The 50 most recent entries, from `print`, standard error and `BugReporter.shared.log`. |
| Network activity | Up to 100 recent requests made through `URLSession.shared`: URL, method, status, duration, headers and the start of the response body. OneClik's own requests are left out. |
| App and device | Bundle identifier, current screen, device model and iOS version. |

Common sensitive headers, such as `Authorization`, `Cookie` and `X-Api-Key`, are
masked. **URLs, response bodies, log messages and screenshots are not masked**,
so avoid logging secrets, and take this data into account in your privacy policy
and App Store privacy details.

## Public API Reference

| Symbol | Description |
|---|---|
| `BugReporter.shared` | The shared SDK instance. |
| `.initialize(config:)` | Sets up the SDK. Call once, before any other API. |
| `.show()` | Opens the report screen. |
| `.showAfterUsageCheck()` | Opens the report screen if your account is within its billing period and screenshot quota; otherwise shows a brief banner. Used by the shake gesture. |
| `.recordScreen(_:)` | Records the name of the current screen. |
| `.log(_:level:)` | Adds a message to the logs included in reports. |
| `.logger` | An `os.Logger` whose recent messages are included in reports. |
| `View.bugReporterScreen(_:)` | SwiftUI modifier that records the screen name when the view appears. |
| `BugReporterConfig(isProduction:projectId:wsKey:)` | The configuration passed to `initialize(config:)`. |

## Environments

| `isProduction` | Environment | Backend |
|---|---|---|
| `true` | Production | `https://prod.api.oneclik.app` |
| `false` | Staging | `https://dev.api.oneclik.app` |

Use `false` only in debug or internal builds. Reports sent to staging do not
reach your production dashboard.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Unable to resolve module dependency: 'OneClik'` | Check that the `OneClik` library is added to your app target, then try **File → Packages → Reset Package Caches** and rebuild. |
| Nothing happens on shake | Test on a physical device: shake detection uses the accelerometer, so the Simulator's **Device → Shake** has no effect. Shake firmly at least four times, and check that `initialize(config:)` has been called. In the Simulator, use `BugReporter.shared.show()`. |
| "You have exhausted your usage, please subscribe." | Your account has reached its screenshot quota or is outside its billing period. |
| "Access denied. Please check your API key." | The usage check failed. Check your workspace key, the `isProduction` value and your network connection. |
| Network requests are missing from reports | Only requests made through `URLSession.shared` are captured, not those from custom `URLSession` instances. |
| Xcode reports that the module can't be imported or its interface can't be built | Update to a newer version of Xcode. |

## Support

For credentials or integration help, contact your OneClik account
representative or visit the OneClik dashboard.
