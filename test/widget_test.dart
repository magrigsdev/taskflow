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

  testWidgets('ouvre le détail, modifie et confirme la suppression', (
    tester,
  ) async {
    final task = Task(
      id: '1',
      title: 'Tâche à modifier',
      description: 'Description initiale',
      dueDate: DateTime(2026, 12, 12),
    );
    SharedPreferences.setMockInitialValues({
      'tasks': jsonEncode([task.toJson()]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text(task.title));
    await tester.pumpAndSettle();
    expect(find.text('Détail de la tâche'), findsOneWidget);
    expect(find.text('Description initiale'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Hero && widget.tag == 'priority-1',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Changer le statut'));
    await tester.pumpAndSettle();
    expect(find.text('Statut : En cours'), findsOneWidget);

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier la tâche'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Titre modifié');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Description modifiée',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Titre modifié'), findsOneWidget);
    expect(find.text('Description modifiée'), findsOneWidget);
    expect(find.text('Statut : En cours'), findsOneWidget);

    await tester.tap(find.byTooltip('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Titre modifié'), findsOneWidget);

    await tester.tap(find.byTooltip('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune tâche pour le moment'), findsOneWidget);
    expect(find.text('Tâche supprimée'), findsOneWidget);
    expect(await StorageService().load(), isEmpty);
  });

  testWidgets('applique et recharge le thème sombre', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(
      (await SharedPreferences.getInstance()).getString('themeMode'),
      'dark',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });
}
