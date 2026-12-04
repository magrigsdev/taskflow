import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/main.dart';
import 'package:taskflow/models/task.dart';
import 'package:taskflow/services/storage_service.dart';

void main() {
  testWidgets('charge une tâche et sauvegarde son nouveau statut', (
    tester,
  ) async {
    final task = Task(
      id: '1',
      title: 'Vérifier la sauvegarde',
      status: TaskStatus.inProgress,
      dueDate: DateTime(2026, 12, 12),
    );
    SharedPreferences.setMockInitialValues({
      'tasks': jsonEncode([task.toJson()]),
    });

    await tester.pumpWidget(const MyApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text(task.title), findsOneWidget);
    expect(find.text('0 / 1 tâches terminées (0 %)'), findsOneWidget);

    await tester.tap(find.byTooltip('Passer à « Terminé »'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 1 tâches terminées (100 %)'), findsOneWidget);
    expect((await StorageService().load()).single.status, TaskStatus.done);
  });
}
