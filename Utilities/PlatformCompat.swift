//
//  PlatformCompat.swift
//  FootyComparePro
//
//  Small helpers so the same SwiftUI views build for macOS, iPhone and iPad.
//

import SwiftUI
#if canImport(AppKit)
import AppKit
typealias PlatformColor = NSColor
typealias PlatformImage = NSImage
#else
import UIKit
typealias PlatformColor = UIColor
typealias PlatformImage = UIImage
#endif

extension Color {

    /// A color that follows the system appearance (Light or Dark mode).
    static func adaptive(
        light: (red: Double, green: Double, blue: Double),
        dark: (red: Double, green: Double, blue: Double)
    ) -> Color {
        #if canImport(AppKit)
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let c = isDark ? dark : light
            return NSColor(calibratedRed: c.red, green: c.green, blue: c.blue, alpha: 1)
        })
        #else
        Color(uiColor: UIColor { traits in
            let c = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.red, green: c.green, blue: c.blue, alpha: 1)
        })
        #endif
    }
}

extension Image {

    /// Creates a SwiftUI image from an `NSImage` (macOS) or `UIImage` (iOS).
    init(platformImage: PlatformImage) {
        #if canImport(AppKit)
        self.init(nsImage: platformImage)
        #else
        self.init(uiImage: platformImage)
        #endif
    }
}

enum PlatformApp {

    /// The app icon image, when the current platform exposes one.
    static var iconImage: PlatformImage? {
        #if canImport(AppKit)
        return NSApp.applicationIconImage
        #else
        return UIImage(named: "AppIcon")
        #endif
    }
}

extension View {

    /// Shows a tooltip on macOS. Does nothing on iPhone and iPad.
    @ViewBuilder
    func platformHelp(_ text: String) -> some View {
        #if os(macOS)
        self.help(text)
        #else
        self
        #endif
    }

    /// Runs an action when the Escape key is pressed (macOS only).
    @ViewBuilder
    func macOnlyOnExit(_ action: @escaping () -> Void) -> some View {
        #if os(macOS)
        self.onExitCommand(perform: action)
        #else
        self
        #endif
    }

    /// Uses the macOS filter inspector, or a sheet on iPhone and iPad.
    @ViewBuilder
    func filterInspector(isPresented: Binding<Bool>) -> some View {
        #if os(macOS)
        self.inspector(isPresented: isPresented) {
            FilterSidebarView()
        }
        #else
        self.sheet(isPresented: isPresented) {
            FilterSidebarView()
        }
        #endif
    }

    /// Link-style button on macOS. Plain accent text on iPhone and iPad.
    @ViewBuilder
    func platformLinkButtonStyle() -> some View {
        #if os(macOS)
        self.buttonStyle(.link)
        #else
        self.buttonStyle(.plain).foregroundStyle(AppTheme.accentBlue)
        #endif
    }

    /// Sets a minimum window size on macOS. iPhone and iPad fill the screen.
    @ViewBuilder
    func platformMinWindowSize(width: CGFloat, height: CGFloat) -> some View {
        #if os(macOS)
        self.frame(minWidth: width, minHeight: height)
        #else
        self
        #endif
    }

    /// Applies the balanced split view style where the platform supports it.
    @ViewBuilder
    func platformSplitViewStyle() -> some View {
        #if os(macOS)
        self.navigationSplitViewStyle(.balanced)
        #else
        self.navigationSplitViewStyle(.automatic)
        #endif
    }
}
