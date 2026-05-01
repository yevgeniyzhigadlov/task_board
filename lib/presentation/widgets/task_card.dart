import 'package:flutter/material.dart';
import '../../models/drag_task_data.dart';
import '../../models/task.dart';
import '../../theme/app_colors.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        task.title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class DraggableTaskCard extends StatelessWidget {
  final Task task;
  final int columnId;
  final VoidCallback? onDragStarted;

  const DraggableTaskCard({
    super.key,
    required this.task,
    required this.columnId,
    this.onDragStarted,
  });

  @override
  Widget build(BuildContext context) {
    return Draggable<DragTaskData>(
      data: DragTaskData(task: task, fromColumnId: columnId),
      onDragStarted: onDragStarted,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 284,
          child: TaskCard(task: task),
        ),
      ),
      childWhenDragging: const SizedBox.shrink(),
      child: TaskCard(task: task),
    );
  }
}
