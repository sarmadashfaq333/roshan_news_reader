# Roshan News Reader

A simple Flutter news reader app for Roshan Microfinance. It loads sample articles, displays details, supports pull-to-refresh, and includes a light/dark theme toggle.

## Setup
1. Make sure you have Flutter installed.
2. Clone this repository.
3. Run `flutter pub get` to install dependencies.
4. Run `flutter run` to start the app locally.

## Testing
- Run `flutter test` to execute the test suite.

## Deployment
To build and publish the web app to GitHub Pages, follow these steps:
1. Make sure your repository is set up with GitHub Actions.
2. Push your changes to the `master` branch.
3. The GitHub Actions workflow (`.github/workflows/deploy.yml`) will automatically run `flutter build web` and deploy the output to the `gh-pages` branch.
4. Once the workflow completes, the app will be live at:
   [https://sarmadashfaq333.github.io/roshan_news_reader/](https://sarmadashfaq333.github.io/roshan_news_reader/)

## Features
- Static list of articles
- Detail screen with navigation
- Pull-to-refresh with simulated network errors
- Light and Dark theme toggle