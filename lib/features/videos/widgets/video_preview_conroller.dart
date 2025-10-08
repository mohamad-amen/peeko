import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

class VideoPreviewController extends StatefulWidget {
  const VideoPreviewController({
    super.key,
    required VideoPlayerController controller,
    required this.onSendPressed,
  }) : videoController = controller;

  final VideoPlayerController videoController;
  final Function() onSendPressed;

  @override
  State<VideoPreviewController> createState() => _VideoPreviewControllerState();
}

class _VideoPreviewControllerState extends State<VideoPreviewController> {
  void playButtonFunction() async {
    if (widget.videoController.value.isPlaying) {
      await widget.videoController.pause();
      setState(() {});
    } else {
      await widget.videoController.play();
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    widget.videoController.addListener(
      () => WidgetsBinding.instance.addPostFrameCallback(
        (timestamp) => setState(() {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Duration videoDuration = widget.videoController.value.duration;
    Duration videoPosition = widget.videoController.value.position;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(width: 10),
        IconButton(
          onPressed: playButtonFunction,
          icon: Icon(
            widget.videoController.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
        Text(
          '${videoPosition.inMinutes.toString().padLeft(2, '0')}:'
          '${videoPosition.inSeconds.toString().padLeft(2, '0')}'
          '/'
          '${videoDuration.inMinutes.toString().padLeft(2, '0')}:'
          '${videoDuration.inSeconds.toString().padLeft(2, '0')}',
        ),
        const SizedBox(width: 10),
        Expanded(
          child: VideoProgressIndicator(
            widget.videoController,
            allowScrubbing: true,
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (dialogContext) => SimpleDialog(
                title: const Text(
                  'Are you sure you want to post this video?',
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: ElevatedButton(
                      onPressed: widget.onSendPressed,
                      child: const Text('yes'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('no'),
                    ),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.send_rounded),
        ),
        const SizedBox(width: 10),
      ],
    );
  }
}
