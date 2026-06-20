# Ewire Shoppy

[![GitHub](https://img.shields.io/badge/GitHub-vaishakh--pk%2FEwire--Shoppy-181717?logo=github)](https://github.com/vaishakh-pk/Ewire-Shoppy)

A Flutter e-commerce application built for the **Ewire Softtech Flutter Developer Machine Test**.

**Discover. Shop. Enjoy.**

| | |
|---|---|
| **Repository** | [github.com/vaishakh-pk/Ewire-Shoppy](https://github.com/vaishakh-pk/Ewire-Shoppy) |
| **Version** | 1.0.0 |
| **Framework** | Flutter 3.9+ / Dart 3.9+ |
| **Platforms** | Android, iOS, Web, macOS, Linux, Windows |
| **State management** | Riverpod |
| **Backend** | [DummyJSON](https://dummyjson.com) (public REST API) |

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Public APIs & External Services](#public-apis--external-services)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Local Storage](#local-storage)
- [Navigation & Screens](#navigation--screens)
- [Getting Started](#getting-started)
- [Build & Run](#build--run)
- [Configuration](#configuration)
- [Testing](#testing)
- [Design System](#design-system)
- [Acknowledgements](#acknowledgements)

---

## About

Ewire Shoppy is a mobile shopping app built with feature-first architecture, Riverpod state management, local Hive persistence, and Material 3 light/dark themes.

Product catalog data is loaded from the free [DummyJSON](https://dummyjson.com) API. Cart, wishlist, and theme preferences are stored locally on-device using Hive, so user data survives app restarts without a backend account system.

---

## Features

### Shopping
- Product listing with category tabs, Flash Deals, and Best Selling sections
- Product detail page with image carousel, ratings, reviews, and stock status
- Category browsing with icon mapping and dedicated category product screens
- Debounced product search (450 ms)
- Pull-to-refresh on the home screen
- Infinite-style product grid with shimmer loading states

### Cart & Checkout
- Add to cart with quantity stepper
- Persistent cart (Hive) across app restarts
- Order summary with shipping calculation
- Multi-step checkout bottom sheet (details → address → review)

### Wishlist
- Save/remove favorites with animated fly-to-tab effect
- Persistent wishlist stored locally via Hive

### UX & UI
- Splash screen with animated branding
- Hero and fade transitions between screens
- Shimmer skeletons for loading states
- Cached network images with placeholders
- Staggered list animations
- Portrait-only layout
- Dark mode toggle with persisted preference

---

## Screenshots

> Add screenshots to a `docs/screenshots/` folder and link them here before publishing to GitHub.

Suggested captures:
- Home (light & dark)
- Product details
- Search results
- Cart & checkout
- Wishlist
- Settings / Profile

---

## Tech Stack

| Package | Version | Purpose |
|---|---|---|
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) | ^2.6.1 | State management |
| [dio](https://pub.dev/packages/dio) | ^5.8.0 | HTTP client |
| [hive](https://pub.dev/packages/hive) / [hive_flutter](https://pub.dev/packages/hive_flutter) | ^2.2.3 / ^1.1.0 | Local persistence |
| [go_router](https://pub.dev/packages/go_router) | ^14.8.1 | Declarative routing |
| [cached_network_image](https://pub.dev/packages/cached_network_image) | ^3.4.1 | Image caching |
| [google_fonts](https://pub.dev/packages/google_fonts) | ^6.2.1 | Poppins typography |
| [shimmer](https://pub.dev/packages/shimmer) | ^3.0.0 | Loading skeletons |
| [lucide_icons](https://pub.dev/packages/lucide_icons) | latest | Icon set |
| [smooth_page_indicator](https://pub.dev/packages/smooth_page_indicator) | ^1.2.0 | Carousel indicators |
| [pull_to_refresh_flutter3](https://pub.dev/packages/pull_to_refresh_flutter3) | ^2.0.2 | Pull-to-refresh |
| [flutter_staggered_animations](https://pub.dev/packages/flutter_staggered_animations) | ^1.1.1 | Grid animations |
| [intl](https://pub.dev/packages/intl) | ^0.20.2 | Currency formatting |

---

## Public APIs & External Services

This app uses **no API keys or authentication**. All network calls are read-only GET requests to public endpoints.

### DummyJSON — Product API

| | |
|---|---|
| **Base URL** | `https://dummyjson.com` |
| **Documentation** | [dummyjson.com/docs](https://dummyjson.com/docs) |
| **Auth** | None required |
| **Rate limits** | Free tier; suitable for development and demos |

Defined in `lib/core/constants/api_constants.dart`.

| Method | Endpoint | Query params | Used for |
|---|---|---|---|
| `GET` | `/products` | `limit`, `skip` | Home product grid (default `limit=100`) |
| `GET` | `/products/{id}` | — | Product detail screen |
| `GET` | `/products/categories` | — | Category list |
| `GET` | `/products/category/{slug}` | `limit`, `skip` | Filter products by category |
| `GET` | `/products/search` | `q` | Search results |

**Example requests:**

```http
GET https://dummyjson.com/products?limit=20&skip=0
GET https://dummyjson.com/products/1
GET https://dummyjson.com/products/categories
GET https://dummyjson.com/products/category/beauty?limit=100
GET https://dummyjson.com/products/search?q=phone
```

**Response shape (products list):**

```json
{
  "products": [ { "id": 1, "title": "...", "price": 9.99, "thumbnail": "...", "images": [] } ],
  "total": 194,
  "skip": 0,
  "limit": 20
}
```

Product images (`thumbnail`, `images[]`) are served from DummyJSON’s CDN (e.g. `cdn.dummyjson.com`). They are loaded at runtime via `cached_network_image`.

### Google Fonts

Typography uses **Poppins**, fetched at runtime by the [`google_fonts`](https://pub.dev/packages/google_fonts) package from Google’s font CDN. An internet connection is required on first launch to download font files; they are cached locally afterward.

### Summary of network dependencies

| Service | URL | Required |
|---|---|---|
| DummyJSON API | `https://dummyjson.com` | Yes — product data |
| DummyJSON CDN | `https://cdn.dummyjson.com` | Yes — product images |
| Google Fonts CDN | `fonts.googleapis.com` / `fonts.gstatic.com` | Yes — first launch typography |

---

## Architecture

The codebase follows a **feature-first clean architecture** with Riverpod providers acting as the application layer (MVVM-style).

```
Presentation (screens/widgets)
        ↓
Application (Riverpod providers / state)
        ↓
Data (repositories)
        ↓
Data sources (remote Dio / local Hive)
```

**Data flow example — products:**

1. `ProductListScreen` watches `productsProvider`
2. Provider calls `ProductRepository`
3. Repository delegates to `ProductRemoteDatasource`
4. Datasource uses `DioClient` → DummyJSON API
5. JSON is mapped to `ProductModel` and rendered in the UI

Error handling is centralized in `DioClient` via `ApiException`.

---

## Project Structure

```
lib/
├── core/
│   ├── constants/       # API URLs, app constants, spacing
│   ├── extensions/      # BuildContext helpers
│   ├── network/         # Dio client, API exceptions
│   ├── router/          # GoRouter configuration
│   ├── storage/         # Hive initialization
│   ├── theme/           # Colors, themes, theme controller
│   └── utils/           # Currency, discount, wishlist animation
├── data/
│   ├── datasources/     # Remote (Dio) and local (Hive) sources
│   ├── models/          # Product, category, cart, response models
│   └── repositories/    # Repository interfaces & implementations
├── features/
│   ├── splash/
│   ├── products/
│   ├── product_details/
│   ├── categories/
│   ├── search/
│   ├── cart/
│   ├── wishlist/
│   └── settings/
└── shared/
    └── widgets/         # Reusable UI components
```

Each feature typically contains:
- `application/` — Riverpod providers and state classes
- `presentation/` — screens and feature-specific widgets

---

## Local Storage

Hive boxes are opened at startup in `HiveService`:

| Box | Key | Stores |
|---|---|---|
| `cart_box` | Cart item entries | Product ID, quantity, serialized product |
| `theme_box` | `theme_mode` | `ThemeMode` (light / dark) |
| `wishlist_box` | `items` | JSON-encoded list of favorited products |

Cart, wishlist, and theme preferences persist across app restarts. No cloud sync or user accounts are implemented.

---

## Navigation & Screens

Routing is handled by **GoRouter** (`lib/core/router/app_router.dart`).

| Route | Screen | Description |
|---|---|---|
| `/` | Splash | Animated logo → navigates to home |
| `/home` | Product List | Greeting, search, categories, deals, grid |
| `/categories` | Categories | Full category list |
| `/cart` | Cart | Items, quantity controls, checkout |
| `/favorites` | Wishlist | Saved products |
| `/profile`, `/settings` | Settings | Dark mode, preferences |
| `/search` | Search | Debounced live search |
| `/product/:id` | Product Details | Carousel, info, add to cart / wishlist |
| `/category/:slug` | Category Products | Products filtered by category slug |

Bottom navigation shell: **Home · Categories · Cart · Favorites · Profile**

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) **3.9.x** or newer
- Dart **3.9.x** or newer
- Android Studio / Xcode (for mobile builds)
- A device, emulator, or simulator with internet access

Verify your setup:

```bash
flutter doctor
```

### Installation

```bash
# Clone the repository
git clone https://github.com/vaishakh-pk/Ewire-Shoppy.git
cd Ewire-Shoppy

# Install dependencies
flutter pub get
```

No `.env` file or API keys are required.

---

## Build & Run

### Run in debug mode

```bash
flutter run
```

Target a specific device:

```bash
flutter devices
flutter run -d chrome          # Web
flutter run -d macos           # macOS
flutter run -d <device-id>     # Android / iOS
```

### Release builds

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (requires macOS + Xcode)
flutter build ios --release

# Web
flutter build web --release
```

### App launcher icons

Icons are generated from `assets/images/ewire_logo.png`:

```bash
dart run flutter_launcher_icons
```

---

## Configuration

| Setting | Location | Default |
|---|---|---|
| API base URL | `lib/core/constants/api_constants.dart` | `https://dummyjson.com` |
| Connect / receive timeout | `lib/core/constants/api_constants.dart` | 15 seconds |
| Shipping cost | `lib/core/constants/app_constants.dart` | `$9.99` |
| Search debounce | `lib/features/search/presentation/search_results_screen.dart` | 450 ms |

To point the app at a different backend, update `ApiConstants.baseUrl` and ensure response JSON matches the existing models in `lib/data/models/`.

---

## Testing

```bash
flutter test
flutter analyze
```

Widget tests live in `test/widget_test.dart`. Add more coverage for providers, repositories, and key widgets as needed.

---

## Design System

| Token | Value |
|---|---|
| Primary | `#6C35E8` |
| Primary light / accent | `#A66CFF` |
| Font | Poppins (Google Fonts) |
| Style | Material 3, rounded cards, light + dark themes |

Theme definitions: `lib/core/theme/app_theme.dart`, `lib/core/theme/app_colors.dart`

---

## Acknowledgements

- [DummyJSON](https://dummyjson.com) — free fake e-commerce API for development
- [Ewire Softtech](https://ewiresofttech.com) — Flutter Developer Machine Test
- Open-source packages listed in [pubspec.yaml](./pubspec.yaml)

---

## License

This project was created as part of the Ewire Softtech Flutter Developer Machine Test. Add a `LICENSE` file to the repository if you intend to open-source it under a specific license (e.g. MIT).

---

<p align="center">
  Built with Flutter · Ewire Shoppy v1.0.0
</p>
