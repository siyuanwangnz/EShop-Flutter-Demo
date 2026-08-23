import 'package:eshop_flutter_demo/features/checkout/domain/todo.dart';
import 'package:eshop_flutter_demo/features/checkout/domain/todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  final List<Todo> _todos = [
    const Todo(id: '1', title: 'Learn Flutter'),
    const Todo(id: '2', title: 'Learn BLoC', completed: true),
  ];

  @override
  Future<List<Todo>> getTodos() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return List.unmodifiable(_todos);
  }

  @override
  Future<void> addTodo(Todo todo) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _todos.add(todo);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final index = _todos.indexWhere((item) => item.id == todo.id);

    if (index == -1) {
      throw Exception('Todo not found');
    }

    _todos[index] = todo;
  }

  @override
  Future<void> deleteTodo(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _todos.removeWhere((todo) => todo.id == id);
  }
}
