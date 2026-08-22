import 'package:equatable/equatable.dart';
import 'package:eshop_flutter_demo/features/auth/domain/auth_repository.dart';
import 'package:eshop_flutter_demo/features/auth/domain/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.checking,
    this.user,
    this.isSubmitting = false,
    this.error,
  });

  final AuthStatus status;
  final User? user;
  final bool isSubmitting;
  final String? error;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    bool clearUser = false,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
  }) => AuthState(
    status: status ?? this.status,
    user: clearUser ? null : user ?? this.user,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    error: clearError ? null : error ?? this.error,
  );

  @override
  List<Object?> get props => [status, user, isSubmitting, error];
}

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthSessionRequested extends AuthEvent {
  const AuthSessionRequested();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested(this.email, this.password);
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

class AuthRegistrationRequested extends AuthEvent {
  const AuthRegistrationRequested(this.name, this.email, this.password);
  final String name;
  final String email;
  final String password;
  @override
  List<Object?> get props => [name, email, password];
}

class AuthProfileUpdateRequested extends AuthEvent {
  const AuthProfileUpdateRequested(this.name, this.email, this.password);
  final String name;
  final String email;
  final String? password;
  @override
  List<Object?> get props => [name, email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthSessionRequested>(_restore);
    on<AuthLoginRequested>(_login);
    on<AuthRegistrationRequested>(_register);
    on<AuthProfileUpdateRequested>(_update);
    on<AuthLogoutRequested>(_logout);
  }

  final AuthRepository _repository;

  Future<void> _restore(
    AuthSessionRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = await _repository.restoreSession();
    emit(
      AuthState(
        status: user == null
            ? AuthStatus.unauthenticated
            : AuthStatus.authenticated,
        user: user,
      ),
    );
  }

  Future<void> _login(AuthLoginRequested event, Emitter<AuthState> emit) async {
    await _submit(
      emit,
      () => _repository.login(email: event.email, password: event.password),
    );
  }

  Future<void> _register(
    AuthRegistrationRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _submit(
      emit,
      () => _repository.register(
        name: event.name,
        email: event.email,
        password: event.password,
      ),
    );
  }

  Future<void> _update(
    AuthProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _submit(
      emit,
      () => _repository.updateProfile(
        name: event.name,
        email: event.email,
        password: event.password,
      ),
    );
  }

  Future<void> _submit(
    Emitter<AuthState> emit,
    Future<User> Function() action,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final user = await action();
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, error: error.toString()));
    }
  }

  Future<void> _logout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
