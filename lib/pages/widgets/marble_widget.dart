import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math/logic/bloc/marble_bloc.dart';

class MarbleWidget extends StatelessWidget {
  final int id;
  final Color color;

  const MarbleWidget({super.key, required this.id, required this.color});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MarbleBloc>();

    return GestureDetector(
      onPanUpdate: (details) {
        bloc.add(MoveMarbleEvent(id, details.delta));
      },
      onPanEnd: (_) {
        bloc.add(PanEndEvent(id)); // 🔹 penting! biar dicek apakah udah di dalam kotak
      },
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: Colors.deepPurple.shade700, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(2, 3),
            ),
          ],
        ),
      ),
    );
  }
}
