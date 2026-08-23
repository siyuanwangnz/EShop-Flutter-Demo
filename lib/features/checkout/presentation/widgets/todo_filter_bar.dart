import 'package:eshop_flutter_demo/features/checkout/presentation/bloc/todo_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TodoFilterBar extends StatelessWidget {
  const TodoFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      // Ignore changes unrelated to the filter.
      buildWhen: (previous, current) {
        return previous.filter != current.filter;
      },
      builder: (context, state) {
        return SegmentedButton<TodoFilter>(
          segments: const [
            ButtonSegment(value: TodoFilter.all, label: Text('All')),
            ButtonSegment(value: TodoFilter.active, label: Text('Active')),
            ButtonSegment(
              value: TodoFilter.completed,
              label: Text('Completed'),
            ),
          ],
          selected: {state.filter},
          onSelectionChanged: (selection) {
            context.read<TodoBloc>().add(TodoFilterChanged(selection.first));
          },
        );
      },
    );
  }
}
