import 'package:eshop_flutter_demo/features/checkout/domain/todo.dart';

abstract interface class TodoRepository {
  Future<List<Todo>> getTodos();

  Future<void> addTodo(Todo todo);

  Future<void> updateTodo(Todo todo);

  Future<void> deleteTodo(String id);
}
