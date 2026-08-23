import 'package:eshop_flutter_demo/features/checkout/data/todo_repository_impl.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/bloc/todo_bloc.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/views/todo_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TodoBloc(TodoRepositoryImpl())..add(const TodosStarted()),
      child: MaterialApp(
        title: 'Flutter Bloc Demo',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const TodoPage(),
      ),
    );
  }
}
