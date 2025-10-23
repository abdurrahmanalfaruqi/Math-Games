import 'package:flutter/material.dart';
import 'package:flutter_math/core/constants/app_colors.dart';

class MarbleWidget extends StatefulWidget {
  final int id;
  final Function(int) onDrag;
  final Color color;

  const MarbleWidget({
    super.key,
    required this.id,
    required this.onDrag,
    this.color = AppColors.primaryDark,
  });

  @override
  State<MarbleWidget> createState() => _MarbleWidgetState();
}

class _MarbleWidgetState extends State<MarbleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Draggable<int>(
      data: widget.id,
      feedback: Transform.scale(
        scale: 1.0, // ukuran feedback sama dengan bola asli
        child: _marbleCircle(widget.color, shadow: true),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _marbleCircle(widget.color),
      ),
      child: FadeTransition(
        opacity: _animation,
        child: _marbleCircle(widget.color),
      ),
    );
  }

  Widget _marbleCircle(Color color, {bool shadow = false}) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: shadow
            ? const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                )
              ]
            : null,
        border: Border.all(color: Colors.white, width: 2),
      ),
      width: 35,   // ✅ ukuran bola lebih besar dari default (40 → 55)
      height: 35,  // ✅ tinggi juga dibesarkan
    );
  }
}
