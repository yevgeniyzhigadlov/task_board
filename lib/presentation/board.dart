import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/board_bloc.dart';
import '../bloc/board_event.dart';
import '../bloc/board_state.dart';
import '../theme/app_colors.dart';
import 'widgets/board_column.dart';
import 'widgets/board_skeleton.dart';

class BoardPage extends StatefulWidget {
  const BoardPage({super.key});

  @override
  State<BoardPage> createState() => _BoardPageState();
}

class _BoardPageState extends State<BoardPage> {
  final ScrollController _boardController = ScrollController();
  Timer? _scrollTimer;

  @override
  void dispose() {
    _boardController.dispose();
    _stopScrollTimer();
    super.dispose();
  }

  void _startScrollTimer(double delta) {
    if (_scrollTimer != null) return;
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!_boardController.hasClients) return;
      final newOffset = _boardController.offset + delta;
      if (newOffset >= 0 && newOffset <= _boardController.position.maxScrollExtent) {
        _boardController.jumpTo(newOffset);
      }
    });
  }

  void _stopScrollTimer() {
    _scrollTimer?.cancel();
    _scrollTimer = null;
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final screenWidth = MediaQuery.of(context).size.width;
    const double hotZoneWidth = 100;
    const double scrollSpeed = 8;

    if (event.position.dx > screenWidth - hotZoneWidth) {
      _startScrollTimer(scrollSpeed);
    } else if (event.position.dx < hotZoneWidth) {
      _startScrollTimer(-scrollSpeed);
    } else {
      _stopScrollTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Board'),
        elevation: 0,
        backgroundColor: AppColors.surface,
        centerTitle: false,
      ),
      body: Listener(
        onPointerMove: _handlePointerMove,
        onPointerUp: (_) => _stopScrollTimer(),
        child: BlocListener<BoardBloc, BoardState>(
          listener: (context, state) {
            if (state is Loaded && state.error != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error!),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<BoardBloc, BoardState>(
            builder: (context, state) {
              return state.when(
                initial: () => const BoardSkeleton(),
                loading: () => const BoardSkeleton(),
                loaded: (columns, error) {
                  if (columns.isEmpty && error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(error, textAlign: TextAlign.center),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<BoardBloc>().add(const Started()),
                            child: const Text('Повторить загрузку'),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _boardController,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(16),
                    itemCount: columns.length,
                    itemBuilder: (context, index) {
                      final column = columns[index];
                      return BoardColumnWidget(
                        key: ValueKey(column.id),
                        column: column,
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
