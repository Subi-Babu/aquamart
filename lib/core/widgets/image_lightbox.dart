import 'package:flutter/material.dart';

/// Full-screen pinch-to-zoom image lightbox dialog (App Polish bonus).
class ImageLightboxDialog extends StatefulWidget {
  const ImageLightboxDialog({
    super.key,
    required this.imageAsset,
    required this.title,
    this.heroTag,
  });

  final String imageAsset;
  final String title;
  final String? heroTag;

  static Future<void> show(
    BuildContext context, {
    required String imageAsset,
    required String title,
    String? heroTag,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close image preview',
      barrierColor: Colors.black.withValues(alpha: 0.92),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => ImageLightboxDialog(
        imageAsset: imageAsset,
        title: title,
        heroTag: heroTag,
      ),
    );
  }

  @override
  State<ImageLightboxDialog> createState() => _ImageLightboxDialogState();
}

class _ImageLightboxDialogState extends State<ImageLightboxDialog> {
  final TransformationController _controller = TransformationController();
  double _scale = 1.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    setState(() {
      if (_scale > 1.2) {
        _controller.value = Matrix4.identity();
        _scale = 1.0;
      } else {
        _controller.value = Matrix4.identity()..scaleByDouble(2.2, 2.2, 1.0, 1.0);
        _scale = 2.2;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.asset(
        widget.imageAsset,
        fit: BoxFit.contain,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: GestureDetector(
                onDoubleTap: _toggleZoom,
                child: InteractiveViewer(
                  transformationController: _controller,
                  minScale: 0.8,
                  maxScale: 4.0,
                  onInteractionEnd: (_) {
                    setState(() {
                      _scale = _controller.value.getMaxScaleOnAxis();
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: widget.heroTag != null
                        ? Hero(tag: widget.heroTag!, child: image)
                        : image,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: _toggleZoom,
                    icon: Icon(
                      _scale > 1.2 ? Icons.zoom_out : Icons.zoom_in,
                      color: Colors.white,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Pinch or double-tap to zoom',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
