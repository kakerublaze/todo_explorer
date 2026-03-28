# 📝 Todos Explorer

A Flutter app that fetches todos from [JSONPlaceholder](https://jsonplaceholder.typicode.com/todos/), displays them in a clean card-based UI, and supports filtering, sorting, searching, favorites, and offline caching — all with real-time connectivity awareness.

[![Download APK](https://img.shields.io/badge/Download-APK-brightgreen?style=for-the-badge&logo=android)](https://appho.st/d/v8VUf2kU)
 
> **Try it now** — download and install the APK directly on any Android device.
 
---
## ✨ Features

| Feature | Details |
|---|---|
| **Todos & Users** | Fetches todos and user profiles from JSONPlaceholder API |
| **Filter** | All / Completed / Pending / Favorites |
| **Sort** | Title A→Z, Z→A · Completed first · Incomplete first |
| **Search** | Highlights matched cards in yellow; search-as-filter toggle |
| **Favorites** | Mark/unmark any todo; persisted across sessions |
| **User Details** | Tap a card to view the assigned user's full profile in a dialog |
| **Offline Cache** | Hive-powered local cache loads instantly on startup |
| **Connectivity** | Live connectivity banner; auto-syncs when back online |
| **Pull to Refresh** | Swipe down to re-fetch both todos and users |
| **Scroll to Top** | FAB appears after scrolling past 100px |
| **Responsive** | Single-column on phones; graceful layout on wider screens |
| **Persistent Preferences** | Filter, sort, and search-toggle preferences survive app restarts |

---

## 🏗️ Architecture

The app follows a clean, layered architecture using **GetX** for state management, dependency injection, and routing.

```
lib/
├── core/
│   ├── constants/       # App-wide constants
│   ├── themes/          # Colors, text styles, theme config
│   └── utils/           # DI, exports barrel, extensions, responsive helper
├── data/
│   ├── enums/           # TodoFilter, SortType, HTTP Method
│   ├── local/           # Hive CacheService + key constants
│   ├── models/          # TodoModel, UserModel
│   └── services/        # RestServices (HTTP layer)
├── modules/
│   ├── home_screen/     # HomeScreen + Controller + Binding + widgets
│   └── widgets/         # Shared widgets (FilterChip, TodoItem, UserDialog)
└── routes/              # AppRoutes + AppPages (GetX named routing)
```

### State Management — GetX

`HomeScreenController` is the single source of truth. It exposes reactive observables (`RxList`, `RxBool`, `Rx<Enum>`) and a computed `visibleTodos` getter that chains filter → search → sort without any intermediate state. The `ever()` helper auto-persists preferences whenever they change.

### Data Flow

```
App Start
  └─► loadFromCache()         ← instant UI from Hive
  └─► syncData()              ← parallel API fetch (todos + users)
        └─► assignAll + cache ← updates UI reactively

Connectivity change
  └─► isOnline = true  ──►  syncData() auto-triggered
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `get` | State management, DI, routing |
| `http` | REST API calls |
| `hive` + `hive_flutter` | Local persistence (filter, sort, todos, users, favorites) |
| `connectivity_plus` | Real-time network status monitoring |
| `flutter_dotenv` | Environment variable management (base URL) |
| `google_fonts` | Typography |
| `logger` | Debug logging |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `^3.11.0`
- Dart SDK `^3.11.0`

### Setup

```bash
# 1. Clone the repo
git clone https://github.com/kakerublaze/todo_explorer.git
cd todo_explorer

# 2. Install dependencies
flutter pub get

# 3. Create the env file (already committed, no changes needed for default setup)
# lib/.env contains BASE_URL=https://jsonplaceholder.typicode.com

# 4. Run the app
flutter run
```

### Build

```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web
```

---

## 🔑 Environment Variables

The base API URL is loaded from `lib/.env` via `flutter_dotenv`:

```env
BASE_URL=https://jsonplaceholder.typicode.com
```

> The `.env` file is declared as a Flutter asset in `pubspec.yaml` so it is bundled at build time.

---

## 📱 Screens & UI

### Home Screen

- **AppBar** — title + sort popup menu
- **Search field** — live search with highlight / filter-mode toggle
- **Filter chips** — All · Completed · Pending · Favorites
- **Todo list** — cards with completion icon, title, ID, user badge, and favorite toggle
- **Bottom bar** — persistent "Showing X of Y todos" counter

### Todo Card

- ✅ Green `check_circle` for completed; ⚪ grey `circle_outlined` for pending
- 🟡 Yellow highlight (`0xFFFFF9C4`) when card matches active search query
- Trailing status badge (Completed / Pending)
- Tap → opens **User Detail Dialog** with name, email, phone, company, and address

---

## ⚙️ Key Implementation Details

**Offline-first loading** — cache is always loaded before any network call, so the UI is populated instantly even with no internet.

**Auto-sync on reconnect** — `connectivity_plus` streams connectivity changes; the controller calls `syncData()` automatically when the device comes back online.

**Persistent preferences** — filter, sort order, and search-as-filter toggle are each written to Hive via `ever()` reactive listeners, so user preferences are restored on the next launch without any manual save calls.

**Search modes**
- *Highlight mode* (default) — shows all todos, matched ones get a yellow card background
- *Filter mode* (toggle on) — only matching todos are shown in the list

---

## 📋 API Reference

| Endpoint | Method | Used for |
|---|---|---|
| `/todos` | GET | Fetch all 200 todos |
| `/users` | GET | Fetch all 10 user profiles |

Source: [jsonplaceholder.typicode.com](https://jsonplaceholder.typicode.com)

---

## 🗂️ Hive Keys

| Key | Type | Stores |
|---|---|---|
| `todos` | `List` | Cached todo list |
| `users` | `List` | Cached user list |
| `favorites` | `List<int>` | Favorited todo IDs |
| `filter` | `String` | Last selected filter |
| `sort` | `String` | Last selected sort type |
| `searchToggle` | `bool` | Search-as-filter toggle state |

---

## 📄 License

This project was built as a assessment. Feel free to use it as a reference.
