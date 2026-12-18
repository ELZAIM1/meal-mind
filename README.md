# MealMind

MealMind is a recipe discovery app built for the Flutter final project. Search for a dish, browse ideas from TheMealDB, read ingredients and instructions, and keep favorites saved on the device.

## Features

- First launch onboarding form with validation and a `go_router` route guard.
- Recipe search and daily inspiration from TheMealDB.
- Recipe details with ingredients and a tappable cooking checklist for every instruction.
- Saved cooking progress, a progress bar, and a cheerful completion message.
- Discover and Saved navigation stays available while viewing a recipe.
- Search updates as you type, with short feedback when a recipe is saved or removed.
- Favorites saved across app restarts with `shared_preferences`.
- Riverpod providers keep network access out of widgets and expose loading, error, and data states.
- Retry actions for failed requests and responsive recipe grids.

## Run locally

1. Install the Flutter SDK and the Android toolchain: <https://docs.flutter.dev/install>.
2. In this directory run `flutter pub get`.
3. Start an Android emulator or connect a device, then run `flutter run`.

The app uses TheMealDB's public test API at `https://www.themealdb.com/api/json/v1/1`. No API key is required for the endpoints used here. Search results support text search; the category chips filter the recipes currently loaded by the API.

## Project structure

```text
lib/
  main.dart                  App theme, router, and onboarding guard
  models/recipe.dart         Recipe model and JSON mapping
  services/recipe_service.dart Dio requests to TheMealDB
  providers/app_providers.dart Riverpod providers and local favorites
  screens/                   Onboarding, discovery, favorites, recipe detail
  widgets/recipe_card.dart   Reusable recipe card
assets/images/               Local fallback image
```

## State flow

`RecipeService` performs HTTP requests and converts API responses to `Recipe` models. `recipeListProvider` and `recipeDetailProvider` expose those operations as `FutureProvider`s. Screens watch provider state to render loading, data, empty, or error UI. `FavoritesNotifier` owns favorite changes and persists the resulting recipe summaries through `SharedPreferencesAsync`. The onboarding form writes its completion flag to local preferences; the router refreshes when that flag changes and redirects incomplete users to onboarding.

## Project requirements covered

- Multiple screens, data passed through the recipe ID route, and a `go_router` onboarding redirect guard.
- Responsive layouts using `Row`, `Column`, `Stack`, `CustomScrollView`, `SliverGrid`, and `LayoutBuilder`.
- Validated onboarding `Form`, `TextFormField`, and `GlobalKey<FormState>`.
- `dio`, model `fromJson`, and API logic in a service rather than widgets, with loading/error/empty/retry handling.
- Persistent local favorites and onboarding completion with `shared_preferences`.
- App colors and text styles in `ThemeData`, plus local `Image.asset` fallback imagery registered in `pubspec.yaml`.
- Organized models, services, providers, screens, and reusable widgets.

## Submission follow-up

Before final submission, run `dart format lib`, `flutter analyze`, and build a release APK with `flutter build apk --release`. Create a public GitHub repository, commit the finished project with a clean history, and attach the APK to a GitHub release or share it through the submission link.
