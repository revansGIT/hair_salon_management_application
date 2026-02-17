# Hair Salon Management Application

A comprehensive cross-platform salon management system built with Flutter, designed to streamline salon operations with separate interfaces for administrators and employees.

## Overview

This application provides a complete business management solution for hair salons and beauty parlors, featuring dual-role access (Admin & Employee), appointment booking, revenue tracking, service management, and detailed reporting capabilities.

## Key Features

### 👨‍💼 **Admin Features**
- 📊 **Dashboard Analytics**: Real-time revenue charts and business insights using FL Chart
- 🏢 **Organization Management**: Multi-location salon setup and configuration
- 👥 **Employee Management**: Add, update, and manage staff members
- 💼 **Service Management**: Create and customize salon services and pricing
- 📅 **Booking Management**: View and manage customer appointments
- 💰 **Transaction Tracking**: Monitor income, expenses, and financial transactions
- 📈 **Reports & Analytics**: Comprehensive business reports and performance metrics
- 🎫 **Subscription Management**: Handle subscription packages and renewals

### 👨‍🔧 **Employee Features**
- 📋 **Personal Dashboard**: Employee-specific metrics and tasks
- 📆 **Service Management**: View and update assigned services
- 💵 **Revenue Tracking**: Monitor personal earnings and commissions
- 📊 **Performance Reports**: Individual performance statistics

## Tech Stack

- **Framework**: Flutter 3.9.2+
- **State Management**: GetX (Reactive state management)
- **Navigation**: GetX Router with feature-based routing
- **Storage**: GetStorage & SharedPreferences for local data persistence
- **HTTP Client**: HTTP package for API communication
- **Charts**: FL Chart for data visualization
- **UI Components**: 
  - Slider Drawer for navigation menu
  - Carousel Slider for image galleries
  - Custom theming system

## Architecture

The app follows a **clean, feature-based architecture** with clear separation of concerns:

```
lib/
├── core/               # Shared resources (themes, API constants)
├── routes/             # App routing configuration
└── features/           # Feature modules
    ├── auth/           # Authentication (sign in/sign up)
    ├── admin/          # Admin-specific features
    │   ├── model/
    │   ├── controller/
    │   ├── presentation/
    │   ├── services/
    │   └── bindings/
    ├── employee/       # Employee-specific features
    │   ├── model/
    │   ├── controller/
    │   └── presentation/
    └── Home/           # Main home screen
```

## Core Functionality

### Authentication System
- Secure sign-in and sign-up flows
- Role-based access control (Admin/Employee)
- Persistent authentication state
- Automatic route initialization based on login status

### Permissions
The app requests the following permissions:
- 📍 Location access
- 📱 Bluetooth connectivity
- 💾 Storage access
- 📷 Camera access
- 🎤 Microphone access

## Dependencies

Key packages used:
- `get` (^4.7.2) - State management and routing
- `get_storage` (^2.1.1) - Fast key-value storage
- `fl_chart` (^1.1.1) - Beautiful charts and graphs
- `http` (^1.5.0) - API communication
- `shared_preferences` (^2.5.3) - Persistent data storage
- `flutter_slider_drawer` (^3.0.2) - Drawer navigation
- `carousel_slider` (^5.1.1) - Image carousels
- `intl` (^0.20.2) - Internationalization
- `permission_handler` (^11.3.1) - Runtime permissions

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/revansGIT/hair_salon_management_application.git
   cd hair_salon_management_application
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API**
   - Update API constants in `lib/core/api/api_constants.dart`

4. **Run the app**
   ```bash
   flutter run
   ```

## Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## Features Breakdown

| Module | Admin | Employee |
|--------|-------|----------|
| Dashboard | ✅ | ✅ |
| Bookings | ✅ (Full access) | ✅ (View only) |
| Services | ✅ (CRUD) | ✅ (View/Update) |
| Employees | ✅ | ❌ |
| Organizations | ✅ | ❌ |
| Transactions | ✅ | ❌ |
| Revenue Reports | ✅ (All) | ✅ (Personal) |
| Subscriptions | ✅ | ❌ |

## Version

Current version: **1.0.0+1**

## License

This project is private and not published to pub.dev.