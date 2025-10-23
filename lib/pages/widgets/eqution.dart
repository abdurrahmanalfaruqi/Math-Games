import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math/logic/bloc/marble_bloc.dart';

class MarbleWidget extends StatelessWidget {
  final int id;
  final Color color;

  const MarbleWidget({
    super.key,
    required this.id,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MarbleBloc>();

    return LongPressDraggable<int>(
      data: id,
      feedback: _buildMarble(color.withOpacity(0.8), 50),
      childWhenDragging: Opacity(
        opacity: 0.4,
        child: _buildMarble(color, 45),
      ),
      onDragUpdate: (details) {
        bloc.add(MoveMarbleEvent(id, details.delta));
      },
      onDragEnd: (details) {
        // jika tidak dijatuhkan ke target apa pun, tidak ubah warna
      },
      child: _buildMarble(color, 45),
    );
  }

  Widget _buildMarble(Color color, double size) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: Colors.black26,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(2, 3),
          ),
        ],
      ),
    );
  }
}
