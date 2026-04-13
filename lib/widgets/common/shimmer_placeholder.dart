import 'dart:ui';

import 'package:flutter/material.dart';

class ShimmerPlaceholder extends StatefulWidget {
  final Color baseColor;
  final Color highlightColor;
  final Duration duration;

  const ShimmerPlaceholder({
    super.key,
    required this.baseColor,
    required this.highlightColor,
    this.duration = const Duration(milliseconds: 1650),
  });

  @override
  State<ShimmerPlaceholder> createState() => _ShimmerPlaceholderState();
}

class _ShimmerPlaceholderState extends State<ShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat();

  @override
  void didUpdateWidget(covariant ShimmerPlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller
        ..duration = widget.duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final progress = Curves.easeInOutCubic.transform(
                  _controller.value,
                );
                final secondaryProgress = Curves.easeInOut.transform(
                  (_controller.value + 0.18) % 1,
                );
                final sweepOffset = lerpDouble(
                  -constraints.maxWidth * 1.4,
                  constraints.maxWidth * 1.4,
                  progress,
                )!;
                final secondaryOffset = lerpDouble(
                  constraints.maxWidth * 1.2,
                  -constraints.maxWidth * 1.2,
                  secondaryProgress,
                )!;
                final pulseOpacity = Tween<double>(begin: 0.08, end: 0.18)
                    .transform(
                        (1 - ((progress * 2) - 1).abs()).clamp(0.0, 1.0));

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: widget.baseColor),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            widget.baseColor,
                            Color.alphaBlend(
                              widget.highlightColor.withValues(alpha: 0.08),
                              widget.baseColor,
                            ),
                            widget.baseColor,
                          ],
                          stops: const [0.0, 0.48, 1.0],
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: pulseOpacity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              widget.highlightColor.withValues(alpha: 0.22),
                              widget.highlightColor.withValues(alpha: 0.05),
                              widget.highlightColor.withValues(alpha: 0.18),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(sweepOffset, 0),
                      child: Transform.rotate(
                        angle: -0.42,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: 0.34,
                            heightFactor: 1.65,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    widget.highlightColor.withValues(alpha: 0),
                                    widget.highlightColor
                                        .withValues(alpha: 0.52),
                                    widget.highlightColor.withValues(alpha: 0),
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(secondaryOffset, 0),
                      child: Transform.rotate(
                        angle: 0.22,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: 0.18,
                            heightFactor: 1.4,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    widget.highlightColor.withValues(alpha: 0),
                                    widget.highlightColor
                                        .withValues(alpha: 0.18),
                                    widget.highlightColor.withValues(alpha: 0),
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
