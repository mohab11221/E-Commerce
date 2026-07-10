# 🛒 E-Commerce App

A full-featured e-commerce mobile application built with **Flutter**, powered by the [DummyJSON API](https://dummyjson.com). Browse products, view details, search, and manage your shopping cart.

## ✨ Features

- 🔐 **Authentication** — Login with secure token-based auth
- 🏠 **Home Screen** — Browse products with category filtering
- 🔍 **Search** — Search products in real-time via API
- 📦 **Product Details** — View full product info, images carousel, reviews, and ratings
- 🛒 **Shopping Cart** — Add/remove products, update quantities, dynamic price calculation
- 🔄 **Pull-to-Refresh** — Refresh products and categories
- 📱 **Responsive Design** — Adaptive layout using ScreenUtil

## 📸 Screenshots

<img width="720" height="1600" alt="WhatsApp Image 2026-07-10 at 11 43 22 PM (1)" src="https://github.com/user-attachments/assets/989f5cb6-435b-4750-81de-7b55e22b3ac2" />
<img width="720" height="1600" alt="WhatsApp Image 2026-07-10 at 11 43 22 PM" src="https://github.com/user-attachments/assets/e1b6bbe8-3b95-4dbc-b5a0-42b6170081eb" />
<img width="720" height="1600" alt="WhatsApp Image 2026-07-10 at 11 43 22 PM (2)" src="https://github.com/user-attachments/assets/28423236-c4f6-4d3b-8cc9-86c1cf683f7c" />



## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.9.2)
- Dart SDK (>= 3.9.2)
- Android Studio / VS Code
- An Android or iOS emulator, or a physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/mohab11221/E-Commerce.git
   cd E-Commerce
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### 🔑 Test Login Credentials

The app uses [DummyJSON Auth API](https://dummyjson.com/docs/auth). Use these credentials to log in:

| Field    | Value        |
|----------|--------------|
| Username | `emilys`     |
| Password | `emilyspass` |

> You can find more test users at [dummyjson.com/users](https://dummyjson.com/users)

## 🏗️ Architecture

The project follows a **feature-based architecture** with the **BLoC pattern** for state management:

```
lib/
├── core/
│   ├── auth/           # Authentication (login, register)
│   ├── constants/      # App-wide constants
│   ├── networking/     # Dio HTTP client & API endpoints
│   ├── routing/        # GoRouter configuration
│   ├── styling/        # Colors, fonts, themes, text styles
│   ├── utils/          # Service locator, storage, helpers
│   └── widgets/        # Shared reusable widgets
├── features/
│   ├── account/        # User account screen
│   ├── address/        # Address management
│   ├── cart_screen/    # Cart (models, repo, cubit, UI)
│   ├── home_screen/    # Home (models, repo, cubit, UI)
│   ├── main_screen/    # Bottom navigation & shared widgets
│   └── product_screen/ # Product details (models, repo, cubit, UI)
└── main.dart
```

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management (Cubit/BLoC) |
| `dio` | HTTP client for API calls |
| `go_router` | Declarative routing |
| `get_it` | Dependency injection |
| `dartz` | Functional programming (Either type) |
| `flutter_screenutil` | Responsive UI sizing |
| `cached_network_image` | Image caching & loading |
| `flutter_secure_storage` | Secure token storage |
| `animated_snack_bar` | Animated notifications |
| `lottie` | Loading animations |
| `pretty_dio_logger` | API request/response logging |

## 🌐 API

This app uses **[DummyJSON](https://dummyjson.com)** — a free fake REST API for testing and prototyping.

| Feature | Endpoint |
|---------|----------|
| Login | `POST /auth/login` |
| All Products | `GET /products` |
| Single Product | `GET /products/{id}` |
| Search Products | `GET /products/search?q={query}` |
| Categories | `GET /products/categories` |
| Products by Category | `GET /products/category/{slug}` |
| User Cart | `GET /carts/user/{userId}` |
| Add Cart | `POST /carts/add` |
| Update Cart | `PUT /carts/{id}` |
| Delete Cart | `DELETE /carts/{id}` |

## 📄 License

This project is open source and available for learning purposes.
