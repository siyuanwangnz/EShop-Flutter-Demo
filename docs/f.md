# Flutter Project Documentation

- [Flutter Project Documentation](#flutter-project-documentation)
  - [1. Base Code Setup](#1-base-code-setup)
  - [2. Project Requirements](#2-project-requirements)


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
1. Bloc
2. Go_Router
3. RESTful API
4. Secure Storage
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