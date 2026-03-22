import 'package:flutter/material.dart';

import '../../widgets/curtain_image.dart';

class FullscreenImageScreen extends StatefulWidget {
  final ImageProvider<Object> imageProvider;
  final String heroTag;

  const FullscreenImageScreen({
    super.key,
    required this.imageProvider,
    required this.heroTag,
  });

  @override
  State<FullscreenImageScreen> createState() => _FullscreenImageScreenState();
}

class _FullscreenImageScreenState extends State<FullscreenImageScreen> {
  final TransformationController _transformationController =
      TransformationController();
  double _verticalDragOffset = 0;
  bool _isDraggingToDismiss = false;

  bool get _isZoomed =>
      _transformationController.value.getMaxScaleOnAxis() > 1.01;

  double get _dragProgress => (_verticalDragOffset.abs() / 220).clamp(0.0, 1.0);

  double get _overlayOpacity => 1 - (_dragProgress * 0.45);

  double get _contentScale => 1 - (_dragProgress * 0.08);

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (_isZoomed) {
      _transformationController.value = Matrix4.identity();
    } else {
      const zoomScale = 2.5;
      final viewport = MediaQuery.sizeOf(context);
      final translateX = (viewport.width - (viewport.width * zoomScale)) / 2;
      final translateY = (viewport.height - (viewport.height * zoomScale)) / 2;

      _transformationController.value = Matrix4.identity()
        ..translateByDouble(translateX, translateY, 0, 1)
        ..scaleByDouble(zoomScale, zoomScale, zoomScale, 1);
    }

    setState(() {});
  }

  void _handleInteractionUpdate(ScaleUpdateDetails details) {
    if (_verticalDragOffset != 0) {
      _verticalDragOffset = 0;
      _isDraggingToDismiss = false;
    }

    setState(() {});
  }

  void _handleInteractionEnd(ScaleEndDetails details) {
    if (_transformationController.value.getMaxScaleOnAxis() < 1.01) {
      _transformationController.value = Matrix4.identity();
    }

    setState(() {});
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    if (_isZoomed) return;

    setState(() {
      _isDraggingToDismiss = true;
      _verticalDragOffset += details.primaryDelta ?? 0;
    });
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    if (_isZoomed) return;

    final velocity = details.primaryVelocity ?? 0;
    final shouldDismiss =
        _verticalDragOffset.abs() > 140 || velocity.abs() > 1000;

    if (shouldDismiss) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _isDraggingToDismiss = false;
      _verticalDragOffset = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: AnimatedContainer(
        duration: _isDraggingToDismiss
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        color: Color.fromRGBO(0, 0, 0, _overlayOpacity),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onDoubleTap: _handleDoubleTap,
                  onVerticalDragUpdate: _handleVerticalDragUpdate,
                  onVerticalDragEnd: _handleVerticalDragEnd,
                  child: LayoutBuilder(
                    builder: (context, constraints) => AnimatedContainer(
                      duration: _isDraggingToDismiss
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      transformAlignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..translateByDouble(0.0, _verticalDragOffset, 0, 1)
                        ..scaleByDouble(
                          _contentScale,
                          _contentScale,
                          _contentScale,
                          1,
                        ),
                      child: InteractiveViewer(
                        transformationController: _transformationController,
                        panEnabled: _isZoomed,
                        clipBehavior: Clip.none,
                        minScale: 1,
                        maxScale: 4,
                        onInteractionUpdate: _handleInteractionUpdate,
                        onInteractionEnd: _handleInteractionEnd,
                        child: Center(
                          child: Hero(
                            tag: widget.heroTag,
                            child: CurtainImage(
                              imageProvider: widget.imageProvider,
                              fit: BoxFit.scaleDown,
                              iconSize: 72,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 120),
                  opacity: _overlayOpacity,
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.38),
                    borderRadius: BorderRadius.circular(16),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
