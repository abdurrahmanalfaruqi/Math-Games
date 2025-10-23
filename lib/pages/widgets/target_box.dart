import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math/logic/bloc/marble_bloc.dart';

class TargetBox extends StatelessWidget {
  final String label;
  final Color color;
  final int total;
  final bool isWrong;
  final List<int> marbles;

  const TargetBox({
    super.key, // 🔹 wajib ada biar bisa pakai GlobalKey
    required this.label,
    required this.color,
    required this.total,
    required this.isWrong,
    required this.marbles,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MarbleBloc>();

    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: color.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isWrong ? Colors.red : Colors.black26,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          "$label\n(${marbles.length}/$total)",
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
