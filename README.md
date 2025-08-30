# Fake Store App 

A clean, modern Flutter application that fetches and displays products from the Fake Store API. 
This app demonstrates best practices in Flutter development, including 
**Clean Architecture**, state management, and responsive UI design.

## Features

### Core Requirements 
- **API Integration**: Fetches product data from `https://fakestoreapi.com/products`
- **Responsive UI**: Clean, consistent design across Android and iOS
- **Product List**: Displays products in an attractive grid layout
- **Product Details**: Comprehensive detail screen with all product information
- **Real-time Search**: Filter products by title, description, or category as you type
- **State Management**: Efficient state management using BLoC pattern
- **Error Handling**: Graceful handling of network failures and empty states
- **Loading Indicators**: Beautiful shimmer loading animations

### Bonus Features 
- **Category Filtering**: Filter products by categories from `/products/categories`
- **Sorting Options**: Sort by price (low to high, high to low), rating, and alphabetically
- **Offline Support**: Hive database for offline product browsing
- **Dark/Light Mode**: Theme toggle with persistent preferences
- **Image Caching**: Efficient image loading with `cached_network_image`
- **Pull to Refresh**: Refresh products with pull-down gesture

## Clean Architecture

This app follows **Clean Architecture** principles with clear separation of concerns across three distinct layers:

```
|-- lib/
|   |-- core/                       # Core Layer (Shared Utilities)
|   |   |-- error/                  # Error handling (Failures & Exceptions)
|   |   |   |-- failures.dart
|   |   |   |__ exceptions.dart
|   |   |-- network/                # Network abstractions
|   |   |   |__ network_info.dart
|   |   |__ theme/                  # App theme configuration
|   |       |__ app_theme.dart
|   |-- data/                       # Data Layer
|   |   |-- datasources/            # Data sources (Remote & Local)
|   |   |   |-- product_remote_datasource.dart
|   |   |   |-- product_remote_datasource_impl.dart
|   |   |   |-- product_local_datasource.dart
|   |   |   |-- product_local_datasource_impl.dart
|   |   |   |__ network_info_impl.dart
|   |   |-- models/                 # Data models with JSON serialization
|   |   |   |-- product_model.dart
|   |   |   |__ product_model.g.dart
|   |   |__ repositories/           # Repository implementations
|   |       |__ product_repository_impl.dart
|   |-- domain/                     # Domain Layer (Business Logic)
|   |   |-- entities/               # Business entities
|   |   |   |__ product.dart
|   |   |-- repositories/           # Repository interfaces
|   |   |   |__ product_repository.dart
|   |   |__ usecases/               # Business use cases
|   |       |-- usecase.dart
|   |       |-- get_all_products.dart
|   |       |-- get_product_by_id.dart
|   |       |-- search_products.dart
|   |       |-- get_categories.dart
|   |       |__ get_products_by_category.dart
|   |-- presentation/               # Presentation Layer (UI)
|   |   |-- bloc/                   # State management (BLoC)
|   |   |   |-- product_bloc.dart
|   |   |   |-- product_event.dart
|   |   |   |-- product_state.dart
|   |   |   |__ theme_bloc.dart
|   |   |-- pages/                  # UI screens
|   |   |   |-- product_list_page.dart
|   |   |   |__ product_detail_page.dart
|   |   |__ widgets/                # Reusable UI components
|   |       |-- product_card.dart
|   |       |__ loading_widget.dart
|   |-- injection_container.dart    # Dependency injection setup
|   |__ main.dart                   # App entry point (Clean & Modular)
```

### Architecture Layers:

**Domain Layer (Business Logic)**
- Contains business entities (Product, Rating)
- Defines repository interfaces
- Implements use cases for business operations
- Independent of external frameworks
- Represents the core business rules

**Data Layer**
- Implements repository interfaces
- Handles data sources (remote API, local cache)
- Manages data models and serialization
- Handles network and cache exceptions
- Provides data to domain layer

**Presentation Layer**
- Contains UI screens and widgets
- Manages application state with BLoC
- Depends only on domain layer
- Handles user interactions and navigation

**Core Layer**
- Shared utilities and abstractions
- Error handling (Failures & Exceptions)
- Network information interface
- Theme configuration (Light & Dark themes)
- Common constants and configurations

### Design Patterns Used:
- **Clean Architecture**: Separation of concerns across layers
- **Repository Pattern**: Data access abstraction
- **Use Case Pattern**: Single responsibility business operations
- **BLoC Pattern**: Predictable state management
- **Dependency Injection**: Inversion of control with GetIt
- **Either Pattern**: Functional error handling with dartz

## Technology Stack

### Core Technologies:
- **Flutter SDK**: Cross-platform mobile development framework
- **Dart**: Programming language optimized for Flutter
- **Clean Architecture**: Layered architecture with separation of concerns
- **BLoC Pattern**: Business Logic Component for state management
- **GetIt**: Service locator for dependency injection
- **Dartz**: Functional programming with Either pattern for error handling

### Key Dependencies:
- **dio**: HTTP client for API communication
- **hive**: NoSQL database for offline storage
- **cached_network_image**: Efficient image loading and caching
- **equatable**: Value equality for models and states
- **shared_preferences**: Persistent storage for user preferences

### Architecture Improvements:
- **Theme Separation**: Dedicated theme configuration module
- **Enhanced Error Handling**: Comprehensive failure management
- **Smart Caching**: Intelligent offline support with API fallbacks
- **Debug Integration**: Built-in logging for development and debugging

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (2.17.0 or higher)
- Android Studio / VS Code with Flutter extension
- iOS Simulator (for iOS development)
- Android Emulator or physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd fake_store
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Build Commands

```bash
# Run in debug mode
flutter run

# Run in release mode
flutter run --release

# Build APK for Android
flutter build apk

# Build iOS app
flutter build ios

# Run tests
flutter test
```

## State Management

The app uses **BLoC (Business Logic Component)** pattern with Clean Architecture:

- **ProductBloc**: Manages product-related state using use cases
- **ThemeBloc**: Manages theme state separately
- **Events**: User actions trigger use cases
- **States**: UI states based on use case results
- **Use Cases**: Bridge between BLoC and business logic

### BLoC Benefits:
- Predictable state changes
- Easy testing with use cases
- Reactive UI updates
- Clear data flow through layers

## API Integration

### Endpoints Used:
- `GET /products` - Fetch all products
- `GET /products/{id}` - Fetch product by ID
- `GET /products/categories` - Fetch all categories
- `GET /products/category/{category}` - Fetch products by category

### Error Handling:
- **Either Pattern**: Success/Failure results
- **Custom Exceptions**: Network, Server, Cache exceptions
- **Custom Failures**: Mapped from exceptions
- **Graceful Fallbacks**: Cached data when API fails

## Offline Support

The app implements comprehensive offline support using **Hive**:

- **Product Caching**: All products cached locally
- **Category Caching**: Categories stored for offline filtering
- **Theme Persistence**: User theme preference saved
- **Automatic Sync**: Fresh data fetched when online
- **Smart Fallbacks**: Cache used when network fails

## UI/UX Features

### Design Highlights:
- **Material Design 3**: Modern, clean interface
- **Comprehensive Theme Support**: Full light/dark mode with proper text visibility
- **Responsive Grid**: Adaptive layout for different screen sizes  
- **Smooth Animations**: Loading shimmer and transitions
- **Accessibility**: Proper contrast ratios and touch targets
- **Intuitive Navigation**: Clear information hierarchy
- **Theme-Aware UI**: All components automatically adapt to selected theme

### User Experience:
- **Pull-to-refresh**: Easy data refresh
- **Enhanced Search Logic**: Proper category-search integration with text clearing
- **API-Based Filtering**: Real-time category filtering with actual API calls
- **Visual Feedback**: Loading states and error messages
- **Offline Capability**: Seamless offline browsing
- **Smart State Management**: Efficient handling of search and filter states

## Testing

Run tests with:
```bash
flutter test
```

### Test Coverage:
- **Unit Tests**: Use cases and business logic
- **Widget Tests**: UI components
- **Integration Tests**: Complete user workflows
- **Repository Tests**: Data layer functionality

## Performance Optimizations

- **Image Caching**: Efficient network image loading
- **List Virtualization**: Memory-efficient product lists
- **Local Storage**: Fast offline data access
- **Lazy Loading**: On-demand widget creation
- **Debounced Search**: Optimized search performance
- **Clean Architecture**: Separation enables better performance

## Architecture Benefits

### Testability
- **Independent Layers**: Each layer can be tested in isolation
- **Use Case Testing**: Business logic testing without UI
- **Repository Testing**: Data access testing with mocks
- **BLoC Testing**: State management testing

### Maintainability
- **Single Responsibility**: Each class has one clear purpose
- **Dependency Inversion**: High-level modules don't depend on low-level
- **Interface Segregation**: Small, focused interfaces
- **Open/Closed Principle**: Open for extension, closed for modification

### Scalability
- **Feature-Based**: Easy to add new features
- **Team Development**: Teams can work on different layers
- **Technology Independence**: Can swap implementations easily
- **Clear Boundaries**: Well-defined layer responsibilities

## Support

If you have any questions or need help, please:
- Open an issue on GitHub
- Check the Flutter documentation
- Review the Clean Architecture documentation
- Review the Fake Store API documentation

---

**Built with ❤️ using Flutter & Clean Architecture**

*This app demonstrates modern Flutter development practices with Clean Architecture and serves as a professional example for e-commerce applications. Recent architectural improvements include theme separation, enhanced search functionality, and comprehensive dark mode support, making it production-ready and maintainable.*#   h e l y x o n _ f a k e _ a p p  
 