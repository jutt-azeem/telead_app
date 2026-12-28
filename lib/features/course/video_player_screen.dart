import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../../core/widgets/ai_widgets.dart';

/// Screen 41. Pops with `true` if the lesson was watched (95% or more).
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({
    super.key,
    required this.title,
    required this.videoUrl,
    this.startAt = Duration.zero,
    this.onSavePosition,
    this.courseId = '',
    this.lessonId = '',
    this.transcript = '',
  });

  final String title;
  final String videoUrl;
  final Duration startAt;
  final ValueChanged<Duration>? onSavePosition;
  final String courseId;
  final String lessonId;
  final String transcript;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final VideoPlayerController _c;
  bool _watched = false;
  bool _failed = false;
  int _lastSaved = 0;
  double _speed = 1.0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _c = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _start();
  }

  Future<void> _start() async {
    try {
      await _c.initialize();
      // Agar video lagbhag khatam ho chuki thi to shuru se chalao
      if (widget.startAt < _c.value.duration * 0.95) {
        await _c.seekTo(widget.startAt);
      }
      if (!mounted) return;
      _c.addListener(_track);
      await _c.play();
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _track() {
    final v = _c.value;
    if (v.duration == Duration.zero) return;
    if (v.position >= v.duration * 0.95) _watched = true;
    // Har 5 second baad position save
    if ((v.position.inSeconds - _lastSaved).abs() >= 5) {
      _lastSaved = v.position.inSeconds;
      widget.onSavePosition?.call(v.position);
    }
  }

  void _summary() {
    _c.pause();
    showAiSummary(context,
        courseId: widget.courseId,
        lessonId: widget.lessonId,
        transcript: widget.transcript);
  }

  void _close() {
    if (_c.value.isInitialized) widget.onSavePosition?.call(_c.value.position);
    Navigator.pop(context, _watched);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _c.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final ms = '${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    return d.inHours > 0 ? '${d.inHours}:$ms' : ms;
  }

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white, fontWeight: FontWeight.w600);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(children: [
            Center(
              child: _failed
                  ? const Text('Video load nahi hui. Internet ya link check karein.',
                  style: white)
                  : _c.value.isInitialized
                  ? AspectRatio(
                  aspectRatio: _c.value.aspectRatio,
                  child: VideoPlayer(_c))
                  : const CircularProgressIndicator(),
            ),
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Row(children: [
                IconButton(
                    onPressed: _close,
                    icon: const Icon(Icons.arrow_back, color: Colors.white)),
                Expanded(
                    child: Text(widget.title,
                        overflow: TextOverflow.ellipsis,
                        style: white.copyWith(fontSize: 18))),
                TextButton.icon(
                    onPressed: _summary,
                    icon: const Icon(Icons.auto_awesome, color: Colors.white),
                    label: const Text('AI Summary', style: white)),
              ]),
            ),
            if (_c.value.isInitialized)
              Positioned(
                left: 16,
                right: 8,
                bottom: 8,
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: _c,
                  builder: (_, v, __) => Row(children: [
                    Text(_fmt(v.position), style: white),
                    IconButton(
                      onPressed: () => v.isPlaying ? _c.pause() : _c.play(),
                      icon: Icon(v.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white),
                    ),
                    Expanded(
                      child: Container(
                        height: 12,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: VideoProgressIndicator(
                          _c,
                          allowScrubbing: true,
                          padding: EdgeInsets.zero,
                          colors: const VideoProgressColors(
                            playedColor: Color(0xFF167F71),
                            bufferedColor: Colors.white38,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(_fmt(v.duration), style: white),
                    PopupMenuButton<double>(
                      tooltip: 'Playback speed',
                      initialValue: _speed,
                      onSelected: (s) {
                        setState(() => _speed = s);
                        _c.setPlaybackSpeed(s);
                      },
                      itemBuilder: (_) => [0.5, 1.0, 1.25, 1.5, 2.0]
                          .map((s) =>
                          PopupMenuItem(value: s, child: Text('${s}x')))
                          .toList(),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text('${_speed}x', style: white),
                      ),
                    ),
                    IconButton(
                        onPressed: _close,
                        icon: const Icon(Icons.fullscreen_exit,
                            color: Colors.white)),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}