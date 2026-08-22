import 'package:eshop_flutter_demo/app/app.dart';
import 'package:eshop_flutter_demo/app/dependencies.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.create();
  runApp(EShopApp(dependencies: dependencies));
}
