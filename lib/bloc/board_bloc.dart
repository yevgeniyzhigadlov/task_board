import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/board_column.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';
import 'board_event.dart';
import 'board_state.dart';

class BoardBloc extends Bloc<BoardEvent, BoardState> {
  final TaskRepository _repository = TaskRepository();

  BoardBloc() : super(const Initial()) {
    on<Started>(_onStarted);
    on<MoveTask>(_onMoveTask);
  }

  Future<void> _onStarted(Started event, Emitter<BoardState> emit) async {
    print('BoardBloc: Loading all tasks...');
    emit(const Loading());
    try {
      final allTasks = await _repository.getTasks();

      final Map<int, List<Task>> groupedTasks = {};
      for (var task in allTasks) {
        groupedTasks.putIfAbsent(task.parentId, () => []).add(task);
      }

      final List<BoardColumn> columns = [];
      groupedTasks.forEach((parentId, tasks) {
        tasks.sort((a, b) => a.order.compareTo(b.order));

        final parentTask = allTasks.cast<Task?>().firstWhere(
          (t) => t?.id == parentId,
          orElse: () => null,
        );

        columns.add(
          BoardColumn(
            id: parentId,
            title: parentTask?.title ?? 'Папка $parentId',
            tasks: tasks,
          ),
        );
      });

      columns.sort((a, b) => a.id.compareTo(b.id));
      emit(Loaded(columns: columns));
    } catch (e) {
      print('BoardBloc error: $e');
      emit(
        Loaded(
          columns: [],
          error:
              "Ошибка загрузки: ${e.toString().replaceFirst('Exception: ', '')}",
        ),
      );
    }
  }

  Future<void> _onMoveTask(MoveTask event, Emitter<BoardState> emit) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    final previousColumns = currentState.columns;

    // проверяем, изменилась ли позиция
    int? oldIndex;
    for (var col in previousColumns) {
      if (col.id == event.fromColumnId) {
        oldIndex = col.tasks.indexWhere((t) => t.id == event.taskId);
        break;
      }
    }

    if (event.fromColumnId == event.toColumnId && oldIndex == event.newIndex) {
      print('BoardBloc: Position not changed, ignoring move');
      return;
    }

    Task? taskToMove;
    for (var col in previousColumns) {
      for (var t in col.tasks) {
        if (t.id == event.taskId) {
          taskToMove = t;
          break;
        }
      }
    }

    if (taskToMove == null) return;

    final newColumns = previousColumns.map((column) {
      var newTasks = List<Task>.from(column.tasks);

      if (column.id == event.fromColumnId) {
        newTasks.removeWhere((t) => t.id == event.taskId);
      }

      if (column.id == event.toColumnId) {
        if (event.fromColumnId == event.toColumnId) {
          newTasks.removeWhere((t) => t.id == event.taskId);
        }

        if (event.newIndex >= newTasks.length) {
          newTasks.add(taskToMove!);
        } else {
          newTasks.insert(event.newIndex, taskToMove!);
        }
      }

      return column.copyWith(tasks: newTasks);
    }).toList();

    emit(Loaded(columns: newColumns));

    try {
      if (event.fromColumnId != event.toColumnId) {
        await _repository.saveTaskField(
          taskMoId: event.taskId,
          fieldName: 'parent_id',
          fieldValue: event.toColumnId,
        );
      }

      await _repository.saveTaskField(
        taskMoId: event.taskId,
        fieldName: 'order',
        fieldValue: event.newIndex + 1,
      );
    } catch (e) {
      print('Failed to save move on backend: $e');
      // В случае ошибки откатываем состояние
      emit(
        Loaded(
          columns: previousColumns,
          error:
              "Ошибка сохранения: ${e.toString().replaceFirst('Exception: ', '')}",
        ),
      );
    }
  }
}
