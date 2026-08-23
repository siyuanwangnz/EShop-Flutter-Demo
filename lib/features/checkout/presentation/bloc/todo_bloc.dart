import 'package:equatable/equatable.dart';
import 'package:eshop_flutter_demo/features/checkout/domain/todo.dart';
import 'package:eshop_flutter_demo/features/checkout/domain/todo_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Events
sealed class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

final class TodosStarted extends TodoEvent {
  const TodosStarted();
}

final class TodoAdded extends TodoEvent {
  const TodoAdded(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

final class TodoToggled extends TodoEvent {
  const TodoToggled(this.todo);

  final Todo todo;

  @override
  List<Object?> get props => [todo];
}

final class TodoDeleted extends TodoEvent {
  const TodoDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class TodoFilterChanged extends TodoEvent {
  const TodoFilterChanged(this.filter);

  final TodoFilter filter;

  @override
  List<Object?> get props => [filter];
}

// States
enum TodoStatus { initial, loading, success, failure }

enum TodoFilter { all, active, completed }

class TodoState extends Equatable {
  const TodoState({
    this.status = TodoStatus.initial,
    this.todos = const [],
    this.filter = TodoFilter.all,
    this.error,
    this.message,
  });

  final TodoStatus status;
  final List<Todo> todos;
  final TodoFilter filter;
  final String? error;

  // Used for one-time UI effects such as SnackBars.
  final String? message;

  List<Todo> get visibleTodos {
    return switch (filter) {
      TodoFilter.all => todos,
      TodoFilter.active => todos.where((todo) => !todo.completed).toList(),
      TodoFilter.completed => todos.where((todo) => todo.completed).toList(),
    };
  }

  int get remainingCount {
    return todos.where((todo) => !todo.completed).length;
  }

  TodoState copyWith({
    TodoStatus? status,
    List<Todo>? todos,
    TodoFilter? filter,
    String? error,
    String? message,
    bool clearError = false,
    bool clearMessage = false,
  }) {
    return TodoState(
      status: status ?? this.status,
      todos: todos ?? this.todos,
      filter: filter ?? this.filter,
      error: clearError ? null : error ?? this.error,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, todos, filter, error, message];
}

// Bloc
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc(this._repository) : super(const TodoState()) {
    on<TodosStarted>(_loadTodos);
    on<TodoAdded>(_addTodo);
    on<TodoToggled>(_toggleTodo);
    on<TodoDeleted>(_deleteTodo);
    on<TodoFilterChanged>(_changeFilter);
  }

  final TodoRepository _repository;

  Future<void> _loadTodos(TodosStarted event, Emitter<TodoState> emit) async {
    emit(
      state.copyWith(
        status: TodoStatus.loading,
        clearError: true,
        clearMessage: true,
      ),
    );

    try {
      final todos = await _repository.getTodos();

      emit(state.copyWith(status: TodoStatus.success, todos: todos));
    } catch (error) {
      emit(state.copyWith(status: TodoStatus.failure, error: error.toString()));
    }
  }

  Future<void> _addTodo(TodoAdded event, Emitter<TodoState> emit) async {
    final title = event.title.trim();

    if (title.isEmpty) {
      emit(state.copyWith(message: 'Enter a todo title'));
      return;
    }

    try {
      final todo = Todo(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
      );

      await _repository.addTodo(todo);
      final todos = await _repository.getTodos();

      emit(
        state.copyWith(
          status: TodoStatus.success,
          todos: todos,
          message: 'Todo added',
          clearError: true,
        ),
      );
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
    }
  }

  Future<void> _toggleTodo(TodoToggled event, Emitter<TodoState> emit) async {
    try {
      final updatedTodo = event.todo.copyWith(completed: !event.todo.completed);

      await _repository.updateTodo(updatedTodo);

      final todos = state.todos.map((todo) {
        return todo.id == updatedTodo.id ? updatedTodo : todo;
      }).toList();

      emit(state.copyWith(todos: todos, clearError: true, clearMessage: true));
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
    }
  }

  Future<void> _deleteTodo(TodoDeleted event, Emitter<TodoState> emit) async {
    try {
      await _repository.deleteTodo(event.id);

      final todos = state.todos.where((todo) => todo.id != event.id).toList();

      emit(
        state.copyWith(todos: todos, message: 'Todo deleted', clearError: true),
      );
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
    }
  }

  void _changeFilter(TodoFilterChanged event, Emitter<TodoState> emit) {
    emit(state.copyWith(filter: event.filter, clearMessage: true));
  }
}
