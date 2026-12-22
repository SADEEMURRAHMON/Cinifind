import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_theme.dart';

/// Minimal tap-to-play video player for a portfolio reel. Loads the
/// video lazily (only on first play) rather than the moment the
/// profile screen opens, so browsing the directory doesn't quietly
/// burn data/bandwidth loading videos nobody asked to watch yet.
class VideoPreviewPlayer extends StatefulWidget {
  final String url;
  const VideoPreviewPlayer({super.key, required this.url});

  @override
  State<VideoPreviewPlayer> createState() => _VideoPreviewPlayerState();
}

class _VideoPreviewPlayerState extends State<VideoPreviewPlayer> {
  VideoPlayerController? _controller;
  bool _loading = false;
  String? _error;

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      await controller.initialize();
      controller.play();
      setState(() {
        _controller = controller;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not load this video.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller != null && _controller!.value.isInitialized) {
      return AspectRatio(
        aspectRatio: _controller!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            VideoPlayer(_controller!),
            IconButton(
              icon: Icon(
                _controller!.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                color: Colors.white,
                size: 32,
              ),
              onPressed: () {
                setState(() {
                  _controller!.value.isPlaying ? _controller!.pause() : _controller!.play();
                });
              },
            ),
          ],
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : _error != null
                  ? Text(_error!, style: const TextStyle(color: AppColors.danger))
                  : IconButton(
                      icon: const Icon(Icons.play_circle_outline,
                          color: AppColors.accent, size: 48),
                      onPressed: _load,
                    ),
        ),
      ),
    );
  }
}
