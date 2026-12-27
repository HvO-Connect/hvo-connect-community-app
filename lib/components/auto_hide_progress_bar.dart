import 'package:flutter/material.dart';

class AutoHideProgressBar extends StatefulWidget {
  final Duration duration;
  final Color color;
  final double height;

  const AutoHideProgressBar({
    super.key,
    required this.duration,
    required this.color,
    this.height = 2.5,
  });

  @override
  State<AutoHideProgressBar> createState() => _AutoHideProgressBarState();
}

class _AutoHideProgressBarState extends State<AutoHideProgressBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.height / 2),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: _controller.value,
                child: Container(color: widget.color),
              ),
            );
          },
        ),
      ),
    );
  }
}
