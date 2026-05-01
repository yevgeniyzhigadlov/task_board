import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/board_bloc.dart';
import '../../bloc/board_event.dart';
import '../../theme/app_colors.dart';
import '../../models/drag_task_data.dart';
import 'drop_indicator.dart';
import 'task_card.dart';

class BoardColumnWidget extends StatefulWidget {
  final dynamic column;

  const BoardColumnWidget({super.key, required this.column});

  @override
  State<BoardColumnWidget> createState() => _BoardColumnWidgetState();
}

class _BoardColumnWidgetState extends State<BoardColumnWidget> {
  int? _hoverIndex;
  bool _isInitialDrag = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(BoardColumnWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.column != oldWidget.column) {
      _hoverIndex = null;
      _isInitialDrag = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.column.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
            ),
          ),
          Expanded(
            child: DragTarget<DragTaskData>(
              onWillAccept: (data) => true,
              onAccept: (data) {
                final targetIndex = _hoverIndex ?? widget.column.tasks.length;
                if (data.fromColumnId == widget.column.id) {
                  setState(() {
                    _hoverIndex = null;
                    _isInitialDrag = false;
                  });
                }

                context.read<BoardBloc>().add(BoardEvent.moveTask(
                      taskId: data.task.id,
                      fromColumnId: data.fromColumnId,
                      toColumnId: widget.column.id,
                      newIndex: targetIndex,
                    ));
                
                Future.microtask(() {
                  if (mounted && _hoverIndex != null) {
                    setState(() {
                      _hoverIndex = null;
                      _isInitialDrag = false;
                    });
                  }
                });
              },
              onMove: (details) {
                final RenderBox box = context.findRenderObject() as RenderBox;
                final localOffset = box.globalToLocal(details.offset);
                double relativeY = localOffset.dy - 56 + _scrollController.offset;
                
                int index = 0;
                double currentY = 0;
                for (int i = 0; i < widget.column.tasks.length; i++) {
                  double cardHeight = 70;
                  if (relativeY < currentY + (cardHeight / 2)) break;
                  currentY += cardHeight;
                  index++;
                }
                
                if (_hoverIndex != index) {
                  setState(() {
                    _hoverIndex = index;
                    _isInitialDrag = false;
                  });
                }
              },
              onLeave: (data) => setState(() {
                _hoverIndex = null;
                _isInitialDrag = false;
              }),
              builder: (context, candidateData, rejectedData) {
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: widget.column.tasks.length + 1,
                  itemBuilder: (context, index) {
                    if (index == widget.column.tasks.length) {
                      return Column(
                        key: const ValueKey('bottom_spacer'),
                        children: [
                          AnimatedDropIndicator(
                            isVisible: _hoverIndex == index,
                            isImmediate: _isInitialDrag,
                          ),
                          const SizedBox(height: 150),
                        ],
                      );
                    }

                    final task = widget.column.tasks[index];
                    return Column(
                      key: ValueKey('container_${task.id}'),
                      children: [
                        AnimatedDropIndicator(
                          isVisible: _hoverIndex == index,
                          isImmediate: _isInitialDrag,
                        ),
                        DraggableTaskCard(
                          key: ValueKey(task.id),
                          task: task,
                          columnId: widget.column.id,
                          onDragStarted: () {
                            setState(() {
                              _hoverIndex = index;
                              _isInitialDrag = true;
                            });
                          },
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
