import 'dart:async';
import 'package:flutter/material.dart';

class VoiceCallScreen extends StatefulWidget {
  final String name;
  const VoiceCallScreen({super.key, required this.name});

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  Timer? timer;
  int seconds = 0;
  bool muted = false;
  bool videoOff = true;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(
        const Duration(seconds: 1), (_) => setState(() => seconds++));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String get duration =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  Widget _button(IconData icon, Color color, Color iconColor, VoidCallback tap) {
    return InkWell(
      onTap: tap,
      customBorder: const CircleBorder(),
      child: CircleAvatar(
          radius: 31,
          backgroundColor: color,
          child: Icon(icon, color: iconColor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF6F9FF);
    const dark = Color(0xFF202244);
    const light = Color(0xFFE8F1FF);
    const blue = Color(0xFF0961F6);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
          backgroundColor: bg, elevation: 0, foregroundColor: dark),
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const Spacer(flex: 2),
              const CircleAvatar(radius: 100, backgroundColor: Colors.black),
              const SizedBox(height: 14),
              Text(widget.name,
                  style: const TextStyle(
                      color: dark, fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('$duration Minutes'),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _button(muted ? Icons.mic_off : Icons.mic, light, dark,
                          () => setState(() => muted = !muted)),
                  const SizedBox(width: 30),
                  _button(Icons.call_end, const Color(0xFFFF0020), Colors.white,
                          () => Navigator.pop(context)),
                  const SizedBox(width: 30),
                  _button(videoOff ? Icons.videocam_off : Icons.videocam, blue,
                      Colors.white, () => setState(() => videoOff = !videoOff)),
                ],
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}