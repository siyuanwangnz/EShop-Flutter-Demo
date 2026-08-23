import 'package:eshop_flutter_demo/features/checkout/domain/todo.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/bloc/todo_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TodoList extends StatelessWidget {
  const TodoList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        return switch (state.status) {
          TodoStatus.initial || TodoStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),

          TodoStatus.failure when state.todos.isEmpty => Center(
            child: FilledButton(
              onPressed: () {
                context.read<TodoBloc>().add(const TodosStarted());
              },
              child: const Text('Retry'),
            ),
          ),

          _ when state.visibleTodos.isEmpty => const Center(
            child: Text('No todos found'),
          ),

          _ => RefreshIndicator(
            onRefresh: () async {
              context.read<TodoBloc>().add(const TodosStarted());
            },
            child: ListView.builder(
              itemCount: state.visibleTodos.length,
              itemBuilder: (context, index) {
                return TodoTile(todo: state.visibleTodos[index]);
              },
            ),
          ),
        };
      },
    );
  }
}

class TodoTile extends StatelessWidget {
  const TodoTile({required this.todo, super.key});

  final Todo todo;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: todo.completed,
        onChanged: (_) {
          context.read<TodoBloc>().add(TodoToggled(todo));
        },
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          decoration: todo.completed ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: IconButton(
        tooltip: 'Delete',
        icon: const Icon(Icons.delete_outline),
        onPressed: () {
          context.read<TodoBloc>().add(TodoDeleted(todo.id));
        },
      ),
    );
  }
}
