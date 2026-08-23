# Flutter Project Documentation

- [Flutter Project Documentation](#flutter-project-documentation)
  - [1. Base Code Setup](#1-base-code-setup)
  - [2. Project Requirements](#2-project-requirements)
  - [3. Code Structure](#3-code-structure)
  - [4. Bloc](#4-bloc)
    - [1. Concepts](#1-concepts)
    - [2. Typical Flow](#2-typical-flow)
    - [3. Main Widgets](#3-main-widgets)
  - [5. Authentication Flow](#5-authentication-flow)
    - [1. Binding Stage](#1-binding-stage)
      - [1. Saved Credit Card](#1-saved-credit-card)
    - [2. Payment Stage](#2-payment-stage)


## 1. Base Code Setup
1. Install fvm: `curl -fsSL https://fvm.app/install.sh | bash`
2. Setup Flutter version: `fvm use {version}` like `fvm use 3.44.0`
3. `.fvmrc` and `.fvm` are created automatically
4. Verify Flutter version `fvm flutter --version`
5. Create a empty project `fvm flutter create . --project-name eshop_flutter_demo`

## 2. Project Requirements
User Experience Requirements:
1. Hundreds of thousands of user payment process
2. Accounts management
3. Redeem discounts

Technical Requirements:
1. State Management: flutter_bloc (provider, flutter_riverpod, get)
2. Navigation: go_router
3. RESTful API: dio
4. Secure Storage: flutter_secure_storage
5. Authentication Flow
6. Mobile Security
7. Offline-tolerant Behavior

Test Requirements:
1. Unit Test
2. Render Test
3. Integration Test

Others:
1. Application Release to AppStore/Google Play
2. Mobile Performance Profiling

## 3. Code Structure
Following feature-first MVVM architecture:
```text
lib/
├── app/
|   ├── router/app_router   # Router
|   └── app                 # Root widget
|
├── core/                   # Global services (Networking, secure storage), errors, shared widgets, configures, utils
└── features/
    └── feature/            # Single feature (auth, products, ...)
        ├── data/           # Repository implementations, data sources (external data interfaces)
        ├── domain/         # repository interfaces (APIs), entities (business objects) 
        └── presentation/   
            ├── bloc/       # events, states and blocs
            ├── widgets/    # reusable widgets
            └── views/      # pages and screens
```

## 4. Bloc

### 1. Concepts
1. Event
2. State
3. Bloc: Receives events and emit states
4. Cubit: emit states directly (simpler alternative)
5. Repository: APIs, databases, data sources

### 2. Typical Flow
Widget -> Event -> Bloc/Cubit -> Repository -> New State -> Widget Rebuild

### 3. Main Widgets
- BlocProvider: Creates and provides a Bloc/Cubit.
- MultiBlocProvider: Provides multiple blocs.
- BlocBuilder: Rebuilds UI when state changes.
- BlocListener: Performs one-off actions such as navigation or snackbars.
- BlocConsumer: Combines builder and listener.
- BlocSelector: Rebuilds only when selected state data changes.
- RepositoryProvider: Injects repositories.


## 5. Authentication Flow
### 1. Binding Stage
#### 1. Saved Credit Card


### 2. Payment Stage