# Flutter Project Documentation

- [Flutter Project Documentation](#flutter-project-documentation)
  - [1. Base Code Setup](#1-base-code-setup)
  - [2. Project Requirements](#2-project-requirements)
  - [3. Code Structure](#3-code-structure)
  - [4. Bloc](#4-bloc)
    - [1. Concepts](#1-concepts)
    - [2. Typical Flow](#2-typical-flow)
    - [3. Main Widgets](#3-main-widgets)
    - [4. Usage](#4-usage)
  - [5. Authentication Flow](#5-authentication-flow)
  - [6. Mobile Security](#6-mobile-security)
  - [7. Offline-tolerant Behavior](#7-offline-tolerant-behavior)
  - [8. Mobile Performance Profiling](#8-mobile-performance-profiling)
  - [9. Flutter Knowledges and Dart Syntax](#9-flutter-knowledges-and-dart-syntax)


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

### 4. Usage
Single-bloc builder:
```dart
Widget build(BuildContext context) {
  return BlocBuilder<CartBloc, CartState>(
    builder: (context, cartState) {
      return MyWidget(cartState: cartState);
    },
  );
}
```

Multi-bloc builders:
```dart
Widget build(BuildContext context) {
  final authState = context.watch<AuthBloc>().state;
  final cartState = context.watch<CartBloc>().state;

  return MyWidget(
    authState: authState,
    cartState: cartState,
  );
}
```

Multi-bloc listeners:
```dart
MultiBlocListener(
  listeners: [
    BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          Navigator.pushReplacementNamed(context, '/home');
        }

        if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
    ),
    BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartCheckoutSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order completed')),
          );
        }
      },
    ),
  ],
  child: const LoginPage(),
);
```

Bloc consumer:
```dart
BlocConsumer<AuthBloc, AuthState>(
  listener: (context, state) {
    // Side effects: navigation, dialogs, snackbars
    if (state is AuthSuccess) {
      Navigator.pushReplacementNamed(context, '/home');
    } else if (state is AuthFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  },
  builder: (context, state) {
    // Build UI
    if (state is AuthLoading) {
      return const CircularProgressIndicator();
    }

    return ElevatedButton(
      onPressed: () {
        context.read<AuthBloc>().add(
          const LoginRequested(),
        );
      },
      child: const Text('Login'),
    );
  },
);
```

Bloc selector:
```dart
BlocSelector<CartBloc, CartState, int>(
  selector: (state) => state.items.length,
  builder: (context, itemCount) {
    return Text('Items: $itemCount');
  },
);
```

Repository provider:
```dart
RepositoryProvider(
  create: (context) => AuthRepository(),
  child: BlocProvider(
    create: (context) => AuthBloc(
      authRepository: context.read<AuthRepository>(),
    ),
    child: const LoginPage(),
  ),
);
```

## 5. Authentication Flow
User authentication:
```mermaid
flowchart TD
    S([Launch]) --> Q{token stored?}
    Q -->|no| L[Login screen]
    Q -->|yes| BIO[Face ID]
    BIO -->|fail| L
    BIO -->|ok| RF[refresh token]
    RF -->|ok| HOME([Home])
    RF -->|rejected| L
    L --> HOME
```
Binding authentication:
```mermaid
flowchart TD
    A([Tap 'Add card']) --> B[GET client_secret<br/>from backend]
    B --> C[Show PSP's native card field]
    C --> D[SDK sends card to PSP<br/>app never sees the number]
    D --> E{3DS needed?}
    E -->|no| F
    E -->|yes| X[Show issuer challenge] --> F
    F[SDK returns pm_id] --> G[Refetch card list<br/>from backend]
    G --> H([Card shown in list])

    style D fill:#e8f0ff
    style G fill:#e0ffe0
```
Payment authentication:
```mermaid
flowchart TD
    A([Tap Pay]) --> B[get or create idemKey<br/>save to disk]
    B --> C[POST /orders]
    C --> D{status?}
    D -->|requires_action| E[SDK shows 3DS] --> F
    D -->|ok| F
    F[Wait for backend to confirm<br/>push or poll] --> G([Success])
    D -->|fail| H[Show error] --> A

    style B fill:#fff0e0
    style F fill:#e0ffe0
```
Crash recover:
```mermaid
flowchart TD
    A([Relaunch]) --> B{idemKey on disk?}
    B -->|no| H([Home])
    B -->|yes| C[GET /orders/:id]
    C --> D{state}
    D -->|succeeded| E([Receipt])
    D -->|failed| F[Retry, same key]
    D -->|processing| C
```

## 6. Mobile Security
## 7. Offline-tolerant Behavior
1. Products cache
2. Payment-idempotency
## 8. Mobile Performance Profiling
1. Flutter DevTools, CPU usage, memory usage
2. FFI
3. Reduce widgets rebuild
4. Optimize lists and images
5. Native platform

## 9. Flutter Knowledges and Dart Syntax
```dart
// Dart Syntax
String name?? = 'Steve'; // Assign if it is null

dynamic d = 'Steve';// Disable compile-time type check
print(d.length); // Works

Object? o = 'Steve'; 
print(o.length);// Compile-time error
if (o is String) {
  print(o.length); // Safe type promotion
}
print((o as String).length); // Safe type promotion

// - async: marks a function that returns a Future.
// - await: waits for a Future without blocking the thread.
// - async*: marks a function that produces a Stream.
// - yield: emits one value into that stream.

// Future
Future<String> fetchUserName() async {
  await Future.delayed(const Duration(seconds: 1));
  return 'Steve';
}

// Stream
Stream<int> countDown() async* {
  for (var number = 3; number >= 1; number--) {
    await Future.delayed(const Duration(seconds: 1));
    yield number;
  }
}

final controller = StreamController<int>(); // .broadcast();

controller.stream.listen((_){}); // Second listener causes a error

controller.add(1);
controller.add(2);
controller.add(3);

// Isolate
Future<void> test() async {
  final result = await Isolate.run(() => calculate(10));
  print(result);
}

// Isolate communication
void worker(SendPort sendPort) {
  final result = 10 * 10;
  sendPort.send(result);
}

Future<void> test() async {
  final receivePort = ReceivePort();

  await Isolate.spawn(worker, receivePort.sendPort);

  final result = await receivePort.first;

  receivePort.close();
}

// Event loop
void main() {
  print('1: synchronous');

  Future(() { //Calling Future(...) schedules it in the event queue
    print('4: future event');
  });

  scheduleMicrotask(() {
    print('3: microtask');
  });

  print('2: synchronous');
}
// Output:
// 1: synchronous
// 2: synchronous
// 3: microtask
// 4: future event

Future<String> fetchName() async {
  print('2: fetching');

  await Future.delayed(const Duration(seconds: 1));

  print('4: completed');
  return 'Steve';
}

Future<void> main() async {
  print('1: start');

  final future = fetchName(); //Async function starts immediately until its first await

  print('3: UI can continue');
  final name = await future;

  print('5: $name');
}
// Output:
// 1: start
// 2: fetching
// 3: UI can continue
// 4: completed
// 5: Steve
```
