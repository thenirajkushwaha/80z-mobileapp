import 'package:flutter/material.dart';

class DotDotDotLoading extends StatefulWidget {
  final Color color;
  final double size;
  final Duration speed;

  const DotDotDotLoading({
    Key? key,
    this.color = Colors.white,
    this.size = 10.0,
    this.speed = const Duration(milliseconds: 300),
  }) : super(key: key);

  @override
  _DotDotDotLoadingState createState() => _DotDotDotLoadingState();
}

class _DotDotDotLoadingState extends State<DotDotDotLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.speed * 3)
      ..repeat();
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _animation,
            builder: (_, __) {
              final t = (_animation.value + index / 3) % 1.0;
              final opacity = t < 0.5 ? t * 2 : (1 - t) * 2;
              return Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
