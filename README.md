# 🚚 Food Delivery Driver App

A modern Flutter-based mobile application designed for food delivery drivers to efficiently manage and complete delivery orders with real-time tracking and status updates.

## ✨ Features

- **User Authentication**
  - Secure login and signup flow
  - Session management

- **Order Management**
  - View assigned orders
  - Real-time order status updates
  - Order details and customer information

- **Real-time Location Tracking**
  - Live driver location tracking
  - Proximity-based status updates
  - Optimized route visualization

- **Order Status Flow**
  - Order confirmation
  - Arrival at restaurant
  - Order pickup confirmation
  - Arrival at customer location
  - Successful delivery

- **Interactive UI/UX**
  - Clean, modern interface
  - Responsive design for all screen sizes
  - Intuitive navigation
  - Status indicators and progress tracking

## 🛠️ Tech Stack

- **Framework**: Flutter
- **State Management**: GetX
- **Navigation**: GetX Navigation
- **UI Components**: Custom widgets with Material Design
- **Location Services**: Geolocator
- **Responsive Design**: ScreenUtil
- **Dependency Injection**: GetX
- **Theming**: Custom theme with light/dark mode support

## 📱 Screenshots
*(Screenshots will be added here)*

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Android Studio / VS Code with Flutter extensions
- Android SDK / Xcode (for building to device/emulator)
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/taran-bansal/driver_app.git
   cd driver_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Configuration

1. **Environment Setup**
   - Copy `.env.example` to `.env` and update with your configuration
   - Update API endpoints and keys as needed

2. **Android Setup**
   - Ensure Android SDK is properly configured
   - Add necessary permissions in `AndroidManifest.xml`

3. **iOS Setup**
   - Run `pod install` in the `ios` directory
   - Update bundle identifier and signing in Xcode
   - Add location usage descriptions in `Info.plist`

## 🏗️ Project Structure

```
lib/
├── app/
│   ├── modules/
│   │   ├── auth/               # Authentication module
│   │   ├── home/               # Home/Dashboard module
│   │   └── order/              # Order management module
│   ├── routes/                 # Application routes
│   └── utils/                  # Utilities and helpers
├── main.dart                   # Application entry point
└── README.md                   # This file
```

## 📝 Code Style

This project follows the [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style) and uses the following tools:

- `dart format` for code formatting
- `flutter analyze` for static code analysis
- `dart fix` for fixing common issues

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- GetX for state management and dependency injection
- All open-source packages used in this project

---

<div align="center">
  Made with ❤️ by Taran Bansal
</div>
