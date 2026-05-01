import 'package:freezed_annotation/freezed_annotation.dart';
import 'task.dart';

part 'board_column.freezed.dart';

part 'board_column.g.dart';

@freezed
abstract class BoardColumn with _$BoardColumn {
  const factory BoardColumn({
    required int id,
    required String title,
    @Default([]) List<Task> tasks,
  }) = _BoardColumn;

  factory BoardColumn.fromJson(Map<String, dynamic> json) =>
      _$BoardColumnFromJson(json);
}
