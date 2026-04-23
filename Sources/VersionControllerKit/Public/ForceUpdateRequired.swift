import SwiftUI

@available(iOS 15.0, macOS 12.0, *)
public extension View {
    func forceUpdateRequired(
        minimumVersion: String? = nil,
        allowCancel: Bool = false
    ) -> some View {
        modifier(
            ForceUpdateRequiredModifier(
                minimumVersion: minimumVersion,
                allowCancel: allowCancel
            )
        )
    }
}
