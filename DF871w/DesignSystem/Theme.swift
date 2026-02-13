//
//  Theme.swift
//  DF871w
//
//  AquaFlow - Design System Theme
//

import SwiftUI

// MARK: - Spacing Scale

enum Spacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}

// MARK: - Corner Radius

enum Radius {
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
}

// MARK: - Theme

struct Theme {
    // Colors
    static let primaryBackground = Color("PrimaryBackground")
    static let secondaryBackground = Color("SecondaryBackground")
    static let cardSurface = Color("CardSurface")
    static let primaryText = Color("PrimaryText")
    static let secondaryText = Color("SecondaryText")
    static let accent = Color("Accent")
    static let accentMuted = Color("AccentMuted")
    static let divider = Color("Divider")
    static let success = Color("Success")
    static let waterAccent = Color("WaterAccent")
    
    // Typography
    static func largeTitle() -> Font { .largeTitle.weight(.bold) }
    static func title() -> Font { .title2.weight(.semibold) }
    static func title3() -> Font { .title3.weight(.semibold) }
    static func headline() -> Font { .headline }
    static func body() -> Font { .body }
    static func callout() -> Font { .callout }
    static func caption() -> Font { .caption }
    static func caption2() -> Font { .caption2 }
}
