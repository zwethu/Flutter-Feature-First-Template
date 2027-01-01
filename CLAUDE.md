# How to work in this repo

1. Follow the folder structure and architecture of this repo.
2. If a task is better with a different structure, STOP and ask first.
   Say what you want to change, and why.
3. For everything else, use your best judgment.

## Ask first

- Add, move or rename a main folder
- Skip a layer, for example a screen that calls a service
- Use a state tool that is not Riverpod, Provider or Bloc
- Add a new package

## New feature

1. Copy `features/feature/` and rename everything.
2. Keep the same layers and file names.
3. In `state/`, keep one folder: riverpod, provider or bloc. Delete the other
   two in your copy. Keep `feature_state.dart`.
4. Do not change `features/feature/`. It is the example.
5. A widget that does not use this feature's model or state goes in
   `core/reusable_widgets/` from the start. `core/` never imports a feature's widgets.
6. If you need a model or repository of another feature, import it from that
   feature. Do not copy or move it.

## Login and notifications

- `features/auth/` is optional. It works only with `USE_FIREBASE=true`.
- A new feature that saves user data adds its `clear()` to
  `AppLocator._clearUserData`.
- A page that a notification can open must be in `AppRoutes.fromNotification`.

## Version update

- `core/update/` works only with `USE_FIREBASE=true`. The keys are in README.md.
- The check must never block the app when it fails.

## Data: offline first

- The screen shows only what is on the phone. State starts with `getAll()` and
  listens to `watchAll()`.
- `add`, `update` and `delete` change the phone first. Then state calls
  `sync()` to send them.
- Screen opens, pull to refresh, or the internet comes back: `sync()`, then
  `loadPage()`.
- The app makes the id, not the backend.

## Code style

- No loose constants or functions. Put them inside a class.
  This keeps Ctrl+Space clean.
- No functions that return a widget, like `Widget _buildList()`. Make a widget
  class in `widgets/`.
- Use `AppColors`, `AppText`, `AppSizes` and `AppAssets` on screens.
- For images from the internet use `AppImage`, not `Image.network`.
- Save login tokens with `flutter_secure_storage`, never with Hive.
- A class gets everything it needs from its constructor, so we can test it.
  Only `main.dart` and `AppRouter` call `AppLocator.get`. Screens, state,
  repositories, services and persistent never do.
- Services, persistent and repositories have a contract:
  `abstract interface class X`. The real class uses `implements X`.
  Names: `FeaturePersistent` and `FeaturePersistentImpl`.
- Services and repositories are singletons, made in `AppLocator`.
  The state of one screen is never a singleton.
- Logout must clear all saved user data.
- Do not write tests for screens.
