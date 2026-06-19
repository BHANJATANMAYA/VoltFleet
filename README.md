# VoltFleet ⚡ EV Fleet Management System

VoltFleet is a production-quality Flutter EV Fleet Management application designed for portfolio showcases and enterprise dashboards. It demonstrates clean architecture, reactive state management using `flutter_bloc`, maps integration, real-time sync via Supabase, and dynamic analytics data plotting.

---

## 📸 Screenshots Overview
1. **Login**: Full-immersive dark theme using Google Fonts 'Space Grotesk' & 'Inter', featuring custom CustomPaint hexagon lightning logo and animated border transitions.
2. **Dashboard**: Stats grids displaying vehicle metrics (Totals, Available, In Use, Charging) alongside animatable activity trends line charts and battery bucket bar charts.
3. **Fleet Directory**: Searchable list of units with multi-status filter chips, interpolating battery bars, and live update tickers.
4. **Vehicle Details**: Full battery arc indicators, recent trip list, charging analytics history, and booking/releasing optimistic UI toggle states.
5. **Live Map**: Interactive dark themed Google Map displaying customized marker bitmap overlays showing battery state dots and vehicle IDs, with periodic simulation updates.
6. **Feedback System**: Trip duration counters, scale-bouncing neon star ratings, select checkbox category chips, and comment submissions.

---

## 🏗️ Architecture

VoltFleet implements **Clean Architecture** combined with a robust **Repository Pattern**:

```
                  ┌───────────────────────────────────────────────┐
                  │              Presentation Layer               │
                  │  (Screens, Widgets, Blocs, Router, Themes)    │
                  └───────────────────────┬───────────────────────┘
                                          │
                                          ▼
                  ┌───────────────────────────────────────────────┐
                  │                 Domain Layer                  │
                  │       (Entities, Usecases, Repositories)      │
                  └───────────────────────┬───────────────────────┘
                                          │
                                          ▼
                  ┌───────────────────────────────────────────────┐
                  │                  Data Layer                   │
                  │     (Models, Datasources, Repo Impls)         │
                  └───────────────────────┬───────────────────────┘
                                          │
                                          ▼
                  ┌───────────────────────────────────────────────┐
                  │                 External APIs                 │
                  │    (Supabase Client, Google Maps, fl_chart)   │
                  └───────────────────────────────────────────────┘
```

---

## 🛠️ Tech Stack & Packages
- **Framework**: Flutter 3.22+ & Dart 3.3+
- **State Management**: `flutter_bloc`
- **Routing**: `go_router` (using ShellRoutes for tab navigation)
- **Database / Back-end**: Supabase (Auth, Postgres, Realtime Streams)
- **Maps**: `google_maps_flutter`
- **Charts**: `fl_chart`
- **Service Locator**: `get_it` (Manual dependency locator extensions)
- **Functional Style**: `dartz` (`Either<Failure, T>` return structures)
- **Loaders**: `shimmer` Skeletons
- **UI Typography**: `google_fonts` (Inter + Space Grotesk)

---

## 🚀 Getting Started

### 1. Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.22.0)
- Google Maps API Key
- Supabase Project Database

### 2. Database Configuration
Open your Supabase SQL Editor and run the script provided in `supabase/schema.sql` to initialize tables, row-level policies, realtime triggers, and seed data.

### 3. Application Setup
Clone and retrieve packages:
```bash
flutter pub get
```

Set up API keys:
- **Supabase credentials**: Initialize your keys in `lib/main.dart`:
```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```
- **Android Maps API Key**: Configure `com.google.android.geo.API_KEY` metadata inside `android/app/src/main/AndroidManifest.xml`.
- **iOS Maps API Key**: Initialize `GMSServices.provideAPIKey()` inside `ios/Runner/AppDelegate.swift`.

Run the application:
```bash
flutter run
```
*Note: Click on "Enter Demo Mode" on the login screen to explore the application features without setting up Supabase connections.*

---

## 📄 License
This project is licensed under the MIT License.
