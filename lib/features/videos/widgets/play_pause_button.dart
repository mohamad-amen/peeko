import 'package:flutter/material.dart';

class PlayPauseButton extends StatelessWidget {
  const PlayPauseButton({
    super.key,
    required this.videoIsPlaying,
    required this.animController,
    required this.curvedAnimation,
  });

  final bool videoIsPlaying;
  final AnimationController animController;
  final Animation<double> curvedAnimation;

  @override
  Widget build(BuildContext context) {
    IconData icon = videoIsPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded;
    List<Shadow> outlineShadows = const [
      Shadow(blurRadius: 5),
    ];

    return AnimatedBuilder(
      animation: animController,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: curvedAnimation.value / 100,
              child: Icon(
                icon,
                size: curvedAnimation.value,
                shadows: outlineShadows,
              ),
            ),
          ],
        );
      },
    );
  }
}
