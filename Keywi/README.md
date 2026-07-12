# Keywi – Keyword Researcher

**Track. Research. Dominate.**

A premium iOS keyword tracking and research app for SEO professionals, content creators, marketers, and agencies.

## Requirements

- Xcode 16.0+
- iOS 17.0+
- Swift 5.9+

## Getting Started

1. Clone the repository
2. Open `Keywi/Keywi.xcodeproj` in Xcode
3. Select your development team in Signing & Capabilities
4. Build and run on simulator or device (⌘R)

On first launch, the app seeds realistic mock data so you can explore all features immediately.

## Architecture

```
Keywi/
├── App/              # App entry point, global state
├── Models/           # SwiftData models (Keyword, Project, RankingRecord, etc.)
├── Services/         # Ranking, tracking, export, notifications, haptics
├── Views/            # SwiftUI screens (Dashboard, Keywords, Projects, Research, Settings)
├── Components/       # Reusable UI components
├── Theme/            # Brand colors, gradients, view modifiers
├── Extensions/       # Color hex, model conformances
├── Resources/        # Assets, localization, privacy manifest
└── KeywiWidget/      # Home Screen widget extension
```

### Key Technologies

- **SwiftUI** – 100% declarative UI
- **SwiftData** – Local persistence with optional CloudKit sync
- **Swift Charts** – Interactive ranking visualizations
- **WidgetKit** – Home Screen widgets

### Service Layer

| Service | Purpose |
|---------|---------|
| `MockRankingService` | Realistic demo data (default) |
| `SerpApiRankingService` | SerpApi integration placeholder |
| `TrackingService` | Daily ranking refresh orchestration |
| `ExportService` | CSV and report export |
| `NotificationService` | Push notification placeholders |
| `HapticService` | Core Haptics feedback |

## Features

### Keyword Management
- Add single or bulk keywords (CSV, paste, manual)
- Projects/campaigns with tags, notes, target positions
- Swipe actions, context menus, search and filter

### Tracking & Data
- Daily ranking tracking (Google Desktop + Mobile, locations)
- 30-day historical data with SwiftData
- Share of Voice, Visibility Score, Estimated Traffic
- Competitor analysis per project

### Research & Insights
- Keyword idea generator with seed terms
- Trend analysis dashboard
- AI insight placeholders for LLM summaries
- Content brief generator (placeholder)

### Visualizations
- Interactive ranking trend charts (7D / 30D / 90D)
- Keyword comparison bar charts
- Visibility heatmaps

### Settings
- SerpApi key configuration
- Offline mode toggle
- Push notifications and daily reports
- Local SEO configuration
- Data export (CSV, reports)
- DE/EN localization

## App Store Readiness

- [x] Privacy Manifest (`PrivacyInfo.xcprivacy`)
- [x] Localization (DE/EN via `Localizable.xcstrings`)
- [x] Accessibility labels on charts and badges
- [x] Dark Mode first design
- [x] iPad adaptive layout (Tab Bar + Sidebar)
- [x] Haptic feedback throughout
- [x] Empty states and onboarding
- [x] Widget extension
- [ ] App Icon assets (add 1024×1024 PNG to `AppIcon.appiconset`)
- [ ] Screenshots for App Store Connect
- [ ] Live Activities (placeholder ready)

## Configuration

### SerpApi Integration

1. Get an API key from [serpapi.com](https://serpapi.com)
2. Open Settings → API Configuration
3. Enable "Use SerpApi" and enter your key

### CloudKit Sync

CloudKit is configured in `Keywi.entitlements`. Enable iCloud capability in Xcode Signing & Capabilities with container `iCloud.app.keywi.ios`.

## License

Proprietary – All rights reserved.
