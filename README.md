# BiblioPoche

A Flutter application for discovering books and managing personal reading progress.

## About the Project

BiblioPoche helps readers organize their books, track their reading activity, and set annual reading goals.

Book information is retrieved from the Open Library API, while personal reading data is stored locally.

## Features

- Search books by title or author.
- Browse book information, including authors, covers, publication year, and available page counts.
- Organize books into three lists:
  - To Read
  - Reading
  - Read
- Track reading progress using the current page and total page count.
- Automatically mark a book as Read when its final page is reached.
- Rate completed books from 1 to 5 stars.
- Set an annual reading goal.
- View reading recommendations.
- Switch between light and dark themes.
- Responsive navigation for mobile and tablet layouts.
- Save library data locally.

## Technologies

- Flutter and Dart
- Flutter Bloc / Cubit
- GoRouter
- Open Library API
- HTTP
- SharedPreferences
- Material 3
- GitHub Actions

## Architecture

The application follows a Clean Architecture-inspired structure, separating the application into core components and feature modules.

```text
lib/
├── core/
│   ├── domain/
│   │   └── entities/
│   ├── router/
│   └── theme/
├── features/
│   ├── home/
│   ├── search/
│   ├── book_details/
│   ├── library/
│   └── settings/
└── main.dart

test/
integration_test/
.github/
└── workflows/
    └── flutter-ci.yml
```

Feature modules separate data, domain, and presentation responsibilities.

## Installation

### Requirements

- Flutter SDK
- Dart SDK
- An IDE such as Visual Studio Code or Android Studio

### Run the application

Clone the repository:

```bash
git clone https://github.com/zizoman02/bibliopoche.git
cd bibliopoche
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Testing

Run the automated tests:

```bash
flutter test
```

Analyze the project:

```bash
flutter analyze
```

The project includes unit and widget tests.

An integration test is also present in `integration_test/`; running it requires a supported native device or emulator.

## Continuous Integration

GitHub Actions automatically runs the following checks when code is pushed or a pull request is opened:

1. Install Flutter dependencies.
2. Run Flutter static analysis.
3. Execute automated tests.

Workflow file: `.github/workflows/flutter-ci.yml`

## API

Book data is provided by the [Open Library API](https://openlibrary.org/developers/api).

## Repository

https://github.com/zizoman02/bibliopoche

---

**BiblioPoche — Organize your reading, one book at a time.**