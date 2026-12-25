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

## Code style

- No loose constants or functions. Put them inside a class.
  This keeps Ctrl+Space clean.
- Use `AppColors`, `AppText`, `AppSizes` and `AppAssets` on screens.
- Services and repositories are singletons, made in `AppLocator`.
  The state of one screen is never a singleton.
- Logout must clear all saved user data.
