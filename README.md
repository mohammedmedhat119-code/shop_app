# Shop App

A Flutter shopping app that lets users log in, browse products with pagination and search, view product details, and save favorites. It works offline after the first load.

## Screenshots

| Onboarding | Login | Home |
|---|---|---|
| <img src="screenshots/onboarding.png" width="200"/> | <img src="screenshots/login.png" width="200"/> | <img src="screenshots/home.png" width="200"/> |

| Details | Favorites |
|---|---|
| <img src="screenshots/details.png" width="200"/> | <img src="screenshots/favorites.png" width="200"/> |

## Features

- Onboarding and login with form validation
- Route guard: the home screen cannot be opened before onboarding and login
- Product list with infinite scroll pagination (GET)
- Search products (GET) and login (POST) using the DummyJSON API
- Loading, error, and empty states, with a Retry button
- Clear error messages based on the `DioException` type
- Favorites saved locally
- Offline mode: products and images are cached after the first load
- Dark mode, saved across restarts
- Pull-to-refresh and Hero animation

## API

[DummyJSON](https://dummyjson.com). Demo account: `emilys` / `emilyspass`.

## Packages Used

| Package | Purpose |
|---|---|
| `go_router` | Navigation, passing data between screens, route guard with `redirect` |
| `dio` | Networking (GET and POST) and `DioException` handling |
| `shared_preferences` | Local storage: token, onboarding flag, favorites, theme, cached products |
| `flutter_riverpod` | State management |
| `cached_network_image` | Caches product images for offline use |
| `flutter_launcher_icons` | Generates the app icon (dev dependency) |

## State Management: Riverpod

I used `flutter_riverpod` because it keeps business logic out of the UI, is easy to test, and lets screens rebuild only when the data they watch changes.

### How state flows

```
UI (ConsumerWidget)  --ref.watch-->  Notifier (state)  --->  Service (Dio / SharedPreferences)
        |                                   ^
        +---------ref.read (actions)--------+
```

1. **Services** (`ApiService`, `StorageService`) talk to the outside world. Widgets never call Dio or SharedPreferences directly.
2. **Providers** expose the services and the app state:
   - `storageServiceProvider` and `apiServiceProvider` (`Provider`): provide the services. `StorageService` is created in `main()` after loading `SharedPreferences` and injected with `overrideWithValue`.
   - `authProvider` (`NotifierProvider`): holds `isLoggedIn` and `onboardingDone`, and handles login and logout.
   - `productsProvider` (`NotifierProvider`): holds the product list, pagination, loading and error state, and the search query.
   - `favoritesProvider` (`NotifierProvider`): holds the favorites and saves them on every change.
   - `themeProvider` (`NotifierProvider`): holds the theme mode and saves it.
3. **UI** reads state with `ref.watch` inside `build` so the screen rebuilds when the state changes, and calls actions with `ref.read(...notifier)` inside callbacks such as `onPressed`.
4. **Router:** `routerProvider` listens to `authProvider`. When the login state changes, the router re-runs `redirect` and moves the user automatically.

`StatefulWidget` is still used where a screen owns local UI objects that need `dispose`: `LoginScreen` (form key, text controllers, password visibility) and `HomeScreen` (scroll and search controllers).

## Project Structure

```
lib/
├── main.dart
├── models/        # Product model (fromJson / toJson)
├── services/      # ApiService (Dio), StorageService (SharedPreferences)
├── providers/     # auth, products, favorites, theme
├── router/        # go_router config and route guard
├── screens/       # onboarding, login, home, details, favorites
├── widgets/       # ProductCard, ErrorView, EmptyView
└── theme/         # ThemeData (light and dark)
```

## Run the Project

```bash
git clone https://github.com/mohammedmedhat119-code/shop_app.git
cd shop_app
flutter pub get
flutter run
```

## Download

The release APK is available in the [Releases](https://github.com/mohammedmedhat119-code/shop_app/releases) page.

> To use the app offline, open it once with internet, log in, and scroll through the products. They will be cached for offline use.