import 'package:material_ui/material_ui.dart';

import 'screens/task_list_screen.dart';
//import 'screens/task_form_screen.dart';

void main() {
  runApp(const MyApp());
}

//
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: const TaskListScreen());
    //return MaterialApp(home: const TaskFormScreen());
  }
}
