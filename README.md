# News Reader (Flutter)

A News Reader app: mock login, infinite-scroll feed, search, offline bookmarks,
light/dark theme, and typed error handling. Data comes from the free
[Spaceflight News API](https://api.spaceflightnewsapi.net/v4/docs/) (no API key needed).

## Project setup

Requirements: latest stable Flutter SDK, Android Studio or VS Code with the Flutter extension.

```bash
# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File setup.ps1
# macOS / Linux
bash setup.sh
```

The script generates the `android/` + `ios/` folders, adds the Android `INTERNET`
permission, runs `flutter pub get` and runs code generation. Then:

```bash
flutter run                      # run on a device/emulator
flutter test                     # unit + widget tests
flutter build apk --release      # APK -> build/app/outputs/flutter-apk/app-release.apk
```

If you already have the platform folders and generated files (`*.g.dart`,
`*.freezed.dart` are committed), plain `flutter pub get && flutter run` is enough.
To regenerate after changing `Article`:
`dart run build_runner build --delete-conflicting-outputs`.

**Demo login:** any valid email and a password of 6+ characters containing a letter and a number.

## Architecture

Feature-first **MVVM** with a repository layer, using **Provider** (`ChangeNotifier` view-models).

```
View (Screens/Widgets)  ->  ViewModel (ChangeNotifier)  ->  Repository  ->  Data sources (Dio API, Hive)
```

- Views only render state and forward user actions.
- View-models hold UI state (`loading / loaded / empty / error`), pagination, search debounce.
- Repositories decide where data comes from (network first, offline cache fallback).
- Data sources are behind interfaces (`NewsApi`, `ArticleCache`, `BookmarkStore`) so they are faked in tests.

## Folder structure

```
lib/
  main.dart, app.dart            # bootstrap + composition root (providers)
  core/                          # constants, failures, Dio setup, router, theme, validators, shared widgets
  features/
    auth/       data/ presentation/        # mock auth, session persistence
    news/       data/ domain/ presentation/  # API, cache, Article model, feed, detail
    bookmarks/  data/ presentation/        # Hive-backed bookmarks
    settings/   presentation/              # persisted theme mode
test/                            # validators, repository, view-models, login widget test
```

## Packages used

| Package | Why |
|---|---|
| provider | State management (ChangeNotifier view-models) |
| dio | HTTP client with timeouts |
| go_router | Routing with an auth redirect guard |
| hive / hive_flutter | Offline bookmarks + cached feed |
| shared_preferences | Session + theme persistence |
| freezed / json_serializable | Immutable `Article` model + JSON (de)serialisation |
| cached_network_image | Thumbnail caching with placeholders |
| url_launcher | Open the full article in the browser |

## Features

- **Auth:** email + password validation, "keep me signed in" session persistence, logout.
- **Home:** cards with thumbnail, title, source, published date, description; infinite scroll, pull-to-refresh, loading / empty / error states.
- **Search:** debounced (400 ms) server-side search by title/keywords, clear button; works offline against the cached feed.
- **Bookmarks:** add/remove from list or detail; persisted in Hive and viewable offline.
- **Theme:** light/dark/system, persisted.
- **Responsive:** one column on phones, multi-column grid on wider screens.

## Error handling

| Case | Behaviour |
|---|---|
| No internet | "You're offline" view with Retry; first page falls back to the cached feed with an offline banner |
| API timeout | Typed `TimeoutFailure` with Retry (also falls back to cache) |
| Invalid response | `InvalidResponseFailure` for malformed JSON / unexpected shape |
| Empty results | Dedicated empty state (with "Clear search" when searching) |
| Pagination failure | Existing items stay; inline retry at the bottom |

## Assumptions

- Spaceflight News API was chosen because it needs no API key, so the app runs without any setup.
- Authentication is mocked; no backend is contacted.
- Offline reading of bookmarks covers article text; thumbnails appear offline only if they were loaded before.
- Offline feed shows the most recent first page that was loaded successfully.

---

## Application Screenshots

### Login
![Login Screen](screenshots/01-login.jpeg)

### Home — News Feed
![Home Feed](screenshots/02-home-feed.jpeg)

### Article Details
![Article Details](screenshots/03-article-details.jpeg)

### Offline Bookmarks
![Bookmarks](screenshots/04-bookmarks.jpeg)

### Loading State
![Loading State](screenshots/05-loading-state.jpeg)

## Download Android APK

Download the latest Android release:

[**Download News Reader APK**](https://github.com/niranjansamantaray03-collab/news_reader/releases/latest/download/news-reader.apk)

### Installation
1. Download `news-reader.apk` on your Android device.
2. Open the downloaded APK.
3. Allow installation from this source if Android requests permission.
4. Complete installation and launch News Reader.

## Assessment Deliverables

- Flutter source code and project documentation.
- Android release APK.
- Application screenshots.
- Unit and widget tests.

