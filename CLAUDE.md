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
3. Do not change `features/feature/`. It is the example.

## Code style

- No loose constants or functions. Put them inside a class.
  This keeps Ctrl+Space clean.
- Use `AppColors`, `AppText`, `AppSizes` and `AppAssets` on screens.
- A class gets everything it needs from its constructor, so we can test it.
  Only `main.dart` and `AppRouter` call `AppLocator.get`. Screens, state,
  repositories, services and persistent never do.
- Services, persistent and repositories have a contract:
  `abstract interface class X`. The real class uses `implements X`.
  Names: `FeaturePersistent` and `FeaturePersistentImpl`.
- Services and repositories are singletons, made in `AppLocator`.
  The state of one screen is never a singleton.
- Logout must clear all saved user data.
