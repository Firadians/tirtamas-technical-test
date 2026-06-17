import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tirtamas_task_manager/core/constants/app_strings.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';
import 'package:tirtamas_task_manager/presentation/widgets/task_status_chip.dart';

void main() {
  testWidgets('TaskStatusChip shows Done for done status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TaskStatusChip(status: TaskStatus.done),
        ),
      ),
    );

    expect(find.text(AppStrings.statusDone), findsOneWidget);
  });

  testWidgets('TaskStatusChip shows Pending for pending status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TaskStatusChip(status: TaskStatus.pending),
        ),
      ),
    );

    expect(find.text(AppStrings.statusPending), findsOneWidget);
  });
}
