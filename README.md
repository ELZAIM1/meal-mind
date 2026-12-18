# MealMind

MealMind is a recipe discovery app built for the Flutter final project. Search for a dish, browse ideas from TheMealDB, read ingredients and instructions, and keep favorites saved on the device.

## Features

- First launch onboarding form with validation and a `go_router` route guard.
- Recipe search and daily inspiration from TheMealDB.
- Recipe details with ingredients and a tappable cooking checklist for every instruction.
- Saved cooking progress, a progress bar, and a cheerful completion message.
- Discover, Saved, and AI navigation stays available across recipe pages.
- Search updates as you type, with short feedback when a recipe is saved or removed.
- Favorites saved across app restarts with `shared_preferences`.
- Riverpod providers keep network access out of widgets and expose loading, error, and data states.
- Change the display name any time from the profile screen.
- Browse the full food categories and cuisines offered by TheMealDB.
- Ask the AI kitchen companion to explain recipe steps, suggest ingredient swaps, adjust portions, or recommend a side dish.
- Retry actions for failed requests and responsive recipe grids.

## Run locally

1. Install the Flutter SDK and the Android toolchain: <https://docs.flutter.dev/install>.
2. In this directory run `flutter pub get`.
3. Start Chrome and run `flutter run -d chrome`, or start an Android emulator/connect a phone and run `flutter run`.

The app uses TheMealDB's public test API at `https://www.themealdb.com/api/json/v1/1`. It loads food categories and cuisines from the API, then fetches matching recipes. No MealDB key is required for these educational endpoints.

## AI cooking helper

MealMind uses **Google Gemini 3.5 Flash-Lite** for its optional cooking chat. The helper can explain a recipe step in simpler words, suggest ingredient swaps, adjust portions, and offer side-dish ideas. It receives the current recipe name, category, cuisine, and ingredients when opened from a recipe page.

1. Create a Gemini API key in [Google AI Studio](https://aistudio.google.com/app/apikey).
2. Run the web app with the key supplied at launch:

   ```powershell
   flutter run -d chrome --dart-define=GEMINI_API_KEY=your_key_here
   ```

Without a key, browsing, profiles, favorites, and cooking checklists still work; the AI chat explains how to configure it. For production, call Gemini through a backend so the API key is not included in a client app.

## Project structure

```text
lib/
  main.dart                  App theme, router, and onboarding guard
  models/recipe.dart         Recipe model and JSON mapping
  services/recipe_service.dart Dio requests to TheMealDB
  providers/app_providers.dart Riverpod providers and local favorites
  services/ai_cooking_service.dart Gemini cooking helper
  screens/                   Onboarding, discovery, favorites, profile, AI, recipe detail
  widgets/recipe_card.dart   Reusable recipe card
assets/images/               Local fallback image
```

## State flow

`RecipeService` performs HTTP requests and converts API responses to `Recipe` models. `recipeListProvider` and `recipeDetailProvider` expose those operations as `FutureProvider`s. Screens watch provider state to render loading, data, empty, or error UI. `FavoritesNotifier` owns favorite changes and persists the resulting recipe summaries through `SharedPreferencesAsync`. The onboarding form writes its completion flag to local preferences; the router refreshes when that flag changes and redirects incomplete users to onboarding.

The user profile stores the display name locally. `AiCookingService` sends the current conversation and optional recipe context to Google's Gemini `generateContent` API; it does not create or modify the recipe database.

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
