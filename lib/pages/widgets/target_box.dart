import 'package:flutter/material.dart';
import 'package:flutter_math/core/constants/app_colors.dart';
import 'package:flutter_math/pages/widgets/marble_widget.dart';

class TargetBox extends StatelessWidget {
  final String label;
  final Color color;
  final List<int> marbles;
  final int total;
  final bool isWrong;
  final Function(int) onAccept;

  const TargetBox({
    super.key,
    required this.label,
    required this.color,
    required this.marbles,
    required this.total,
    required this.isWrong,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<int>(
      onWillAccept: (_) => true,
      onAccept: onAccept,
      builder: (context, candidateData, rejectedData) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(10),
          width: 120, // ✅ diperlebar (dari 90)
          height: 150, // ✅ sedikit lebih tinggi (dari 120)
          decoration: BoxDecoration(
            color: color.withOpacity(0.4),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isWrong
                  ? Colors.red
                  : candidateData.isNotEmpty
                      ? AppColors.primaryDark
                      : Colors.transparent,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Label warna
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Grid bola di dalam kotak
              Expanded(
                child: GestureDetector(
                  onTapDown: (_) {
                    if (marbles.isNotEmpty) {
                      final last = marbles.last;
                      onAccept(last);
                    }
                  },
                  behavior: HitTestBehavior.translucent,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: GridView.builder(
                      key: ValueKey(marbles.length),
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                      ),
                      itemCount: marbles.length,
                      itemBuilder: (context, i) {
                        final id = marbles[i];
                        return MarbleWidget(
                          id: id,
                          onDrag: (id) {},
                          color: color,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
