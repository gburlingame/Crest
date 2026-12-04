import AppKit

/// Thundermist: keeps a Quick Window's page drawing while the window is on
/// screen, even when a Crest window in front covers all of it.
///
/// Chromium stops drawing the pages of a window it finds covered, either
/// because macOS says so or because one of the app's own windows in front
/// holds the whole of it. A Quick Window usually sits within the browser
/// window it opened over, so once that window comes forward Chromium marks
/// the Quick Window covered and its page goes blank, which is how Mission
/// Control then shows it. Chromium keeps the mark as the window's `occluded`
/// value and announces each change with its checker's key; this clears the
/// mark whenever it is set on a window that is on screen, and leaves a
/// minimized one, or one hidden with the app, to Chromium.
@MainActor
final class BrowserQuickWindowCoverExemption: NSObject {
    // MARK: - Static Variables

    /// The key Chromium's occlusion checker puts in the notices it posts.
    private static let checkerKey = "WebContentsOcclusionCheckerMac"
    /// The window value Chromium keeps its mark in, through its own
    /// `isOccluded` and `setOccluded:`.
    private static let markKey = "occluded"

    // MARK: - Initializers

    /// Keeps the page of `window` drawing while the window is on screen.
    init(window: NSWindow) {
        super.init()
        NotificationCenter.default.addObserver(
            self, selector: #selector(coverChanged), name: NSWindow.didChangeOcclusionStateNotification,
            object: window)
    }

    // MARK: - Actions - Cover

    @objc private func coverChanged(_ notification: Notification) {
        guard notification.userInfo?[Self.checkerKey] != nil, let window = notification.object as? NSWindow,
            window.isVisible, !window.isMiniaturized,
            window.responds(to: NSSelectorFromString("isOccluded")),
            window.responds(to: NSSelectorFromString("setOccluded:")),
            window.value(forKey: Self.markKey) as? Bool == true
        else { return }
        window.setValue(false, forKey: Self.markKey)
    }
}
