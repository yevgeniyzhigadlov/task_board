import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';

part 'task.g.dart';

@freezed
abstract class Task with _$Task {
  const factory Task({
    @JsonKey(name: 'indicator_to_mo_id') required int id,
    @JsonKey(name: 'name') required String title,
    @JsonKey(name: 'parent_id') required int parentId,
    @JsonKey(name: 'order') required int order,
    @Default('') String description,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
