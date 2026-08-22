# EShop Flutter Demo

A Material 3 Flutter client for the EShop API, organized with feature-first
MVVM. Blocs are the view models, domain objects and repository contracts form
the model, and Flutter pages/widgets are the views.

## Architecture

```text
lib/
├── app/                 # Composition root, router, and navigation shell
├── core/                # Networking, secure storage, errors, and shared UI
└── features/
    ├── auth/            # Login, registration, profile session
    ├── products/        # Product list and details
    ├── cart/            # Persistent cart and checkout state
    ├── checkout/        # Shipping, payment, and order review
    ├── orders/          # Order creation, history, payment, delivery
    └── profile/         # Profile editing and order history view
```

Each feature uses the applicable subset of:

```text
feature/
├── data/                # Dio/storage repository implementations
├── domain/              # Entities and repository contracts
└── presentation/        # Bloc view models, pages, and widgets
```

## Configuration

The production demo API is the default. Override it at compile time:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000
```

Authentication and cart/checkout state are persisted with
`flutter_secure_storage`. API requests attach the stored bearer token through
a Dio interceptor.
