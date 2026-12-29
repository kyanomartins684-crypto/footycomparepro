//  IconComposerNotes.swift
//
//  Status: the layered app icon is wired into the Mac target now.
//
//  Wired:
//  - Resources/AppIcon.icon is compiled by actool with AppIcon as the app icon.
//  - INFOPLIST_KEY_CFBundleIconFile is set to AppIcon.icon in project.yml.
//
//  Fallback:
//  - The old 1024 PNG asset-catalog assets are still in Assets.xcassets and
//    remain the fallback for older macOS releases.
//
//  Design source:
//  - Resources/IconDesign/icon_1024.png is the preview PNG.
//  - Resources/IconDesign/IconDesign.md documents layers, colours, and
//    Icon Composer settings.
//
//  Not done yet:
//  - Replace the placeholder layers in Resources/AppIcon.icon/Layers with the
//    final artwork from Icon Composer before release. The current layers are
//    the 1024 preview PNG duplicated into Background.png, Mid.png and
//    Foreground.png as a structural placeholder.
//
import SwiftUI
