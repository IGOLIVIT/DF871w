# AquaFlow

A beautiful hydration tracker that turns drinking water into a visual, calming ritual.

## Features

- **Ultra-fast water logging** — One-tap add from app and widgets
- **Visual progress** — Liquid fill, wave, or ring styles
- **Smart daily goal** — Adapts to your behavior with optional suggestions
- **Reminders** — Calm, encouraging notifications
- **Offline-first** — Fully functional without internet
- **Widgets** — Quick Add, Hydration Ring, Minimal Text

## Requirements

- iOS 17+
- Xcode 15+
- Swift 5.9+

## Setup

1. Open `DF871w.xcodeproj` in Xcode
2. Select your development team for signing
3. Build and run (⌘R)

### Widget Extension

To enable widgets:

1. File → New → Target → Widget Extension
2. Name it `AquaFlowWidget`
3. Add the App Group capability `group.ioi.DF871w` to both the main app and widget targets
4. Copy or link the files from `AquaFlowWidget/AquaFlowWidget.swift` into the widget target

### URL Scheme (for widget deep links)

In Xcode: Target → Info → URL Types → + 

- URL scheme: `aquaflow`
- Identifier: `ioi.DF871w`
- Role: Editor
- Path: `add/<amount>` (e.g. `aquaflow://add/250`)

## Architecture

```
DF871w/
├── App/              # RootView, MainTabView, AppState
├── DesignSystem/     # Theme, LiquidFillView
├── Models/           # WaterLog, Preferences (SwiftData)
├── Persistence/      # ModelContainerProvider
├── Features/
│   ├── Today/        # Main hydration screen
│   ├── History/      # Day-by-day history
│   ├── Insights/     # Charts, streaks, trends
│   ├── Onboarding/   # 4-screen flow
│   └── Settings/     # Preferences, export/import
├── Services/
│   ├── HydrationCalculator
│   ├── GoalSuggestionService
│   ├── StreakCalculator
│   ├── NotificationService
│   ├── ExportImportService
│   ├── WidgetDataProvider
│   └── HealthKitService (feature flag)
└── AquaFlowWidget/   # Widget extension code
```

## Tests

```bash
# Unit tests
xcodebuild test -scheme DF871w -destination 'platform=iOS Simulator,name=iPhone 16'

# Or run tests in Xcode: ⌘U
```

### Test Coverage

- **HydrationCalculatorTests** — Goal suggestion, unit conversion
- **StreakCalculatorTests** — Current streak, best streak
- **ExportImportTests** — Export/import round-trip
- **DF871wUITests** — Add water, undo, navigation

## QA Checklist

- [ ] **iPhone SE** — Layout, no clipped text
- [ ] **iPhone 15 Pro Max** — Large screen layout
- [ ] **iPad Air 11"** — Two-column behavior, touch targets
- [ ] **Widgets** — Quick Add, Ring, Minimal refresh correctly
- [ ] **Dark mode** — All screens
- [ ] **Reminder flow** — Permission request, scheduling
- [ ] **Reduce Motion** — Static fill fallback
- [ ] **Performance** — Smooth with 5k+ logs
- [ ] **Export/Import** — Round-trip data integrity

## Design Tokens

- **Spacing**: 4, 8, 12, 16, 24, 32
- **Radius**: 12, 16, 24
- **Colors**: PrimaryBackground, SecondaryBackground, CardSurface, PrimaryText, SecondaryText, Accent, WaterAccent, Success

## License

Proprietary.
