# A2 Implementation Guide

This document explains my Assignment 2 Flutter app in simple language, covering the main features, architecture, and how to run it.

## What This App Does

This app is a UPEI news reader.

It does three main things:

1. Loads real UPEI news articles from the UPEI RSS feed.
2. Remembers which articles the user has already read.
3. Lets the user save articles for offline reading later.

The app lives inside the `A2/` folder and is the actual Flutter project for Assignment 2.

## Main Features

The app includes:

- a main news list screen
- a saved articles screen
- an article details screen
- routing between screens using `go_router`
- read tracking that persists after restarting the app
- offline saving using Hive
- separation between UI and data logic using BLoC and a repository
- mocked tests for the `UPEINewsSource`

## App Routes

The app uses three routes:

- `/` for the main article list
- `/saved` for saved articles
- `/article/:id` for article details

These routes are set up in `lib/main.dart`.

## Beginner-Friendly Architecture

The app is organized into layers so that each part has one main responsibility.

### UI Layer

These are the visible screens:

- `lib/news/view/screens/news_list_screen.dart`
- `lib/news/view/screens/saved_news_screen.dart`
- `lib/news/view/screens/news_details_screen.dart`

The UI layer shows information to the user and sends events when the user taps buttons or opens articles.

### BLoC Layer

The BLoC layer controls app behavior and state updates:

- `lib/news/bloc/news_event.dart`
- `lib/news/bloc/news_state.dart`
- `lib/news/bloc/news_bloc.dart`

The BLoC listens for events like:

- app started
- refresh requested
- article opened
- save toggled

Then it updates the state that the screens display.

### Repository Layer

The repository is:

- `lib/news/repository/news_repository.dart`

The repository combines:

- online RSS data
- read state from local storage
- saved article data from local storage
- in-memory caching

This keeps the UI and BLoC from needing to know low-level storage details.

### Source Layer

The source contract is:

- `lib/news/model/fetcher/news_gen.dart`

The real implementation is:

- `lib/news/model/fetcher/upei_news_source.dart`

This layer is responsible for downloading and parsing real UPEI news.

## How Real Data Is Loaded

The app fetches RSS data from:

- `https://www.upei.ca/feeds/news.rss`

Inside `UPEINewsSource`, the app:

1. fetches the RSS feed using `http.Client`
2. parses the XML using `webfeed`
3. creates `Article` objects from the RSS items
4. strips HTML tags from descriptions
5. fetches each article page
6. tries to extract the main image from `.medialandscape img`
7. falls back to `og:image` if needed

This makes the app use real UPEI content instead of fake generated data.

## Article Model

The main data model is:

- `lib/news/model/article.dart`

Each article stores:

- `id`
- `title`
- `body`
- `author`
- `date`
- `imageUrl`
- `link`
- `isRead`
- `isSaved`

The article ID is based on the RSS item link so it stays stable across app launches.

## Read Tracking

When the user opens an article:

1. the detail screen sends a `NewsArticleOpened` event
2. the BLoC calls the repository
3. the repository stores the article ID in Hive
4. the article is marked as read in memory

When the app starts again, read IDs are loaded from Hive and merged back into the articles.

## Saved Articles And Offline Reading

The app uses Hive to store saved articles locally.

This means the app saves the article data itself, not just the ID.

So when the user saves an article:

1. the detail screen sends a save toggle event
2. the repository writes the article map into Hive
3. the saved screen can display it later even after restarting the app

This is how the offline reading feature works.

## Routing And Back Navigation

The app uses `go_router` for declarative routing.

For article details, I used `context.push(...)` so the detail screen appears on top of the current page and shows a back button automatically.

For the saved screen, I added back navigation so the user can return to the main article list easily.

## Preventing Excessive Loading

The repository keeps an in-memory list of cached articles.

This helps avoid unnecessary refetching when moving between screens.

That supports the assignment requirement to avoid excessive loading.

## Loading And Error Handling

The main list screen shows:

- a loading spinner while data is loading
- an error message if loading fails
- the current article list when data is available

This helps prevent frozen-looking screens.

## Testing

The main source tests are in:

- `test/upei_news_source_test.dart`

These tests use a mocked `http.Client`, which means they do not depend on the real internet.

The tests cover:

- successful RSS parsing
- successful image extraction
- failed RSS response
- missing optional fields
- image fallback behavior
- no-image fallback behavior

## Important Packages Used

The app uses these packages:

- `flutter_bloc` for state management
- `go_router` for routing
- `hive` and `hive_flutter` for local persistence
- `http` for network requests
- `webfeed` for RSS parsing
- `html` for HTML parsing
- `equatable` for value equality
- `intl` for date formatting

## How To Run The App

From the repository root:

```bash
cd A2
flutter pub get
flutter run
```

If Flutter is not on your shell path, you can run:

```bash
/Users/arjunsapkota/development/flutter/bin/flutter pub get
/Users/arjunsapkota/development/flutter/bin/flutter run
```

## How To Run Checks

From inside `A2/`:

```bash
/Users/arjunsapkota/development/flutter/bin/flutter analyze
/Users/arjunsapkota/development/flutter/bin/flutter test
```

## Final Summary

This project refactors the old fake news app into a real UPEI news reader with:

- real network data
- BLoC-based state management
- route-based navigation
- read tracking
- offline article saving
- local persistence with Hive
- mocked tests for the source layer

The most important things I implemented were:

- replacing fake data with the UPEI RSS feed
- separating UI and data logic
- saving read and saved article state
- adding declarative routing
- testing the source layer with mocked HTTP responses
