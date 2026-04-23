# VersionControllerKit

```swift
// Example
import SwiftUI

@main
struct recordGameApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
                .forceUpdateRequired(allowCancel: true)
        }
    }
}
```