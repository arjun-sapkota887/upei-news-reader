# UPEI News Reader

A Flutter mobile app that reads live news from the UPEI RSS feed, tracks articles the user has opened, and lets users save stories for offline reading.

## Overview

This project fetches real UPEI news articles, displays them in a mobile-friendly interface, and stores user activity locally so read and saved articles persist across app restarts.

## Features

- Live UPEI news feed integration using RSS
- Article details view with extracted images and cleaned descriptions
- Read-status tracking that persists locally
- Save-for-later offline reading
- Declarative routing with `go_router`
- BLoC-based state management
- Repository layer separating UI from data logic
- Unit tests for the UPEI news source with mocked HTTP responses

## Tech Stack

- Flutter
- Dart
- flutter_bloc
- go_router
- Hive
- http
- webfeed
- html

## Project Structure

```text
.
├── README.md
├── resources/
└── A2/
    ├── lib/
    ├── test/
    ├── android/
    └── ios/
```

The Flutter application itself is located in `A2/`.

## Getting Started

### Prerequisites

- Flutter SDK installed
- Android Studio or VS Code with Flutter support
- A connected emulator or physical device

### Run the App

From the repository root:

```bash
cd A2
flutter pub get
flutter run
```

## Testing

Run tests from the Flutter project folder:

```bash
cd A2
flutter test
```

## Data Source

This app uses the official UPEI RSS news feed:

[https://www.upei.ca/feeds/news.rss](https://www.upei.ca/feeds/news.rss)

## Notes

This project was originally developed as part of a mobile development course and has been kept here as a personal portfolio project showcasing Flutter app architecture, local persistence, API integration, and testing.
