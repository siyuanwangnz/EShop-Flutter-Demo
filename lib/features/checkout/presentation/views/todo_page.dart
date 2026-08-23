import 'package:eshop_flutter_demo/features/checkout/presentation/bloc/todo_bloc.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/widgets/todo_filter_bar.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/widgets/todo_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TodoBloc, TodoState>(
      listenWhen: (previous, current) {
        return previous.message != current.message ||
            previous.error != current.error;
      },
      listener: (context, state) {
        final text = state.error ?? state.message;
        if (text != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(text)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Todo BLoC Demo'),
          actions: [
            // Rebuilds only when remainingCount changes.
            BlocSelector<TodoBloc, TodoState, int>(
              selector: (state) => state.remainingCount,
              builder: (context, remainingCount) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(child: Text('$remainingCount remaining')),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            _buildAddForm(),
            const TodoFilterBar(),
            const Expanded(child: TodoList()),
          ],
        ),
      ),
    );
  }

  Widget _buildAddForm() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'New todo',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _addTodo(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: _addTodo, child: const Text('Add')),
        ],
      ),
    );
  }

  void _addTodo() {
    context.read<TodoBloc>().add(TodoAdded(_controller.text));

    if (_controller.text.trim().isNotEmpty) {
      _controller.clear();
    }
  }
}
