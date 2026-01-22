# 🌤️ Skyly – Flutter Weather App

Skyly is a mobile weather application built with Flutter, providing real-time weather data through a clean, modern, and user-friendly interface.
The app allows users to view weather conditions based on their current location or by searching for a city manually.

Skyly is a lightweight and modern weather application built with Flutter.
It provides real-time weather updates, hourly and daily forecasts, and location-based data
through a clean and intuitive user interface.

This project is actively maintained and prepared for Google Play Store release.


---
## 🌍 Why Skyly?

Skyly focuses on delivering essential weather information without unnecessary complexity.
The goal is to provide users with fast, accurate, and visually clear weather data,
while keeping the user experience simple and distraction-free.

---

## ✨ Features

- Location-based weather information
- City search using Geocoding API
- Hourly and daily weather forecasts
- Temperature, humidity, wind speed, and "feels like" metrics
- Modern and fully responsive UI
- Simple local storage usage
- Enhanced user experience with Lottie animations

---

## 🧠 Technical Overview

### Technologies
- Flutter (Dart)
- REST API integration
- HTTP networking
- Asynchronous programming (async / await)
- Null safety

### Packages Used
- http – API requests
- geolocator – Accessing device location
- intl – Date & time formatting
- shared_preferences – Local data storage
- lottie – Animations

---

## 🗂️ Project Structure

lib/
├── data/
│   ├── geocoding_service.dart
│   └── weather_service.dart
│
├── features/
│   ├── search/
│   │   └── premium_search_sheet.dart
│   │
│   └── weather/
│       ├── helpers/
│       │   ├── time_utils.dart
│       │   └── weather_utils.dart
│       │
│       ├── models/
│       │   └── weather_ui_model.dart
│       │
│       └── widgets/
│           ├── hero_scene.dart
│           ├── home_content.dart
│           ├── hourly_strip_scene.dart
│           ├── daily_forecast_scene.dart
│           └── metrics_row.dart

A feature-based architecture is used to improve readability, scalability, and maintainability.

---

## 🧪 Testing & Code Quality

- Flutter lints enabled
- Golden Toolkit integration prepared for UI testing

---

## 🚀 Getting Started

1. Clone the repository:
   git clone https://github.com/EmreCfc/skyly.git

2. Navigate to the project directory:
   cd skyly

3. Install dependencies:
   flutter pub get

4. Run the app:
   flutter run

---

## 📸 Screenshots (Google Play Preview)

<div align="center">
  <img src="assets/screenshots/homepage_overcast_night.png" alt="Overcast Night Weather Screen" width="200"/>
  <img src="assets/screenshots/homepage_overcast_day.png" alt="Overcast Day Weather Screen" width="200"/>
  <img src="assets/screenshots/homepage_clear_night.png" alt="Clear Night Weather Screen" width="200"/>
  <img src="assets/screenshots/homepage_rain.png" alt="Rainy Weather Screen" width="200"/>
  <img src="assets/screenshots/homepage_snow.png" alt="Snowy Weather Screen" width="200"/>
  <img src="assets/screenshots/search.png" alt="City Search Screen" width="200"/>
</div>


---

## 📲 Download

🚧 Coming soon on Google Play Store

The application is currently being prepared for release.
A public download link will be added here after publication.


## 🎯 Future Improvements

- Introduce state management (Riverpod / Bloc)
- Increase unit and widget test coverage
- iOS support
- Light / Dark theme support

---

## 💡 What I Learned

- Consuming REST APIs and handling asynchronous data in Flutter
- Structuring a Flutter project using feature-based architecture
- Managing location permissions and basic error handling
- Building responsive and reusable UI components

---

## 🔐 Privacy & Permissions

Skyly respects user privacy and only requests permissions that are required
for core functionality.

- Location permission is used solely to provide location-based weather information.
- No personal data is stored, shared, or sold.
- The application does not use analytics or third-party tracking tools.

---

## 🏷️ Versioning

- Current version: v1.0.0 (pre-release)
- Platform: Android
- Release type: Initial public release

---

## 📄 License

This project is shared for portfolio and evaluation purposes only.
See the LICENSE file for more details.

---

## 👤 Developer

Emre Çifci  
Junior Flutter Developer  
GitHub: https://github.com/EmreCfc 
LinkedIn: https://linkedin.com/in/emrecifci

