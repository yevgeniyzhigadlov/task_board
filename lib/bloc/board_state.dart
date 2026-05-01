import 'package:freezed_annotation/freezed_annotation.dart';
import '../models/board_column.dart';

part 'board_state.freezed.dart';

@freezed
abstract class BoardState with _$BoardState {
  const factory BoardState.initial() = Initial;

  const factory BoardState.loading() = Loading;

  const factory BoardState.loaded({
    required List<BoardColumn> columns,
    String? error,
  }) = Loaded;
}
