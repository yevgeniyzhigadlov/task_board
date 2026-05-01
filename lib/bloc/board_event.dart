import 'package:freezed_annotation/freezed_annotation.dart';

part 'board_event.freezed.dart';

@freezed
abstract class BoardEvent with _$BoardEvent {
  const factory BoardEvent.started() = Started;

  const factory BoardEvent.moveTask({
    required int taskId,
    required int fromColumnId,
    required int toColumnId,
    required int newIndex,
  }) = MoveTask;
}
