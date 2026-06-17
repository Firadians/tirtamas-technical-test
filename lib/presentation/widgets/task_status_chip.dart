import 'package:flutter/material.dart';
import 'package:tirtamas_task_manager/core/constants/app_strings.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

class TaskStatusChip extends StatelessWidget {
  const TaskStatusChip({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final isDone = status == TaskStatus.done;
    final color = isDone ? Colors.green : Colors.orange;
    final textColor = isDone ? Colors.green.shade700 : Colors.orange.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        isDone ? AppStrings.statusDone : AppStrings.statusPending,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
