import AppKit
import SwiftUI

/// The New Tab bar's field: a native editor the window makes its keyboard
/// focus the moment the field lands in it, so the first keys typed after ⌘T
/// reach it. A SwiftUI field asked for focus as it appears can believe it has
/// focus while the window still sends keys elsewhere. Return hands the text
/// to `submit`; Escape calls `cancel`.
struct BrowserNewTabField: NSViewRepresentable {
    // MARK: - Variables

    let submit: @MainActor (String) -> Void
    let cancel: @MainActor () -> Void

    // MARK: - Actions - Hosting

    func makeNSView(context: Context) -> NSTextField {
        let field = FocusingField(string: "")
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.font = .preferredFont(forTextStyle: .title2)
        field.placeholderString = String(localized: "Search or Enter URL…")
        field.lineBreakMode = .byClipping
        field.maximumNumberOfLines = 1
        field.cell?.wraps = false
        field.cell?.isScrollable = true
        field.delegate = context.coordinator
        field.setAccessibilityIdentifier("new-tab-field")
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: NSTextField, context: Context) {
        context.coordinator.submit = submit
        context.coordinator.cancel = cancel
    }

    func makeCoordinator() -> Coordinator { Coordinator(submit: submit, cancel: cancel) }

    /// A field that takes its window's keyboard focus once it is in one.
    private final class FocusingField: NSTextField {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard window != nil else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self, let window = self.window else { return }
                window.makeFirstResponder(self)
            }
        }
    }

    @MainActor
    final class Coordinator: NSObject, NSTextFieldDelegate {
        // MARK: - Variables

        var submit: @MainActor (String) -> Void
        var cancel: @MainActor () -> Void

        // MARK: - Initializers

        init(submit: @escaping @MainActor (String) -> Void, cancel: @escaping @MainActor () -> Void) {
            self.submit = submit
            self.cancel = cancel
        }

        // MARK: - Actions - Editing

        /// Opens the text on Return and puts the bar away on Escape, unless
        /// an input method is composing, which owns both keys then.
        func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            guard !textView.hasMarkedText() else { return false }
            if selector == #selector(NSResponder.insertNewline(_:)) {
                submit(textView.string)
                return true
            }
            if selector == #selector(NSResponder.cancelOperation(_:)) {
                cancel()
                return true
            }
            return false
        }
    }
}
