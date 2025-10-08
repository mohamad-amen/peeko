import 'dart:io';

import 'package:flutter/material.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/features/videos/services/media_service.dart';
import 'package:go_router/go_router.dart';
import 'package:peeko/features/videos/providers/videos_provider.dart';
import 'package:peeko/features/videos/widgets/video_preview_conroller.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

class VideoPreview extends StatefulWidget {
  const VideoPreview({required this.videoFile, super.key});

  final File videoFile;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  MediaService mediaService = getIt<MediaService>();
  late VideoPlayerController videoController;
  late VideosProvider videoProvider;

  Future<void> initVideoController() async {
    videoController = VideoPlayerController.file(widget.videoFile);
    await videoController.initialize();

    setState(() {});
  }

  Size videoDimensions() {
    if (videoController.value.rotationCorrection == 90 ||
        videoController.value.rotationCorrection == 270) {
      return videoController.value.size.flipped;
    }

    return videoController.value.size;
  }

  @override
  void initState() {
    initVideoController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    videoProvider = Provider.of<VideosProvider>(context);

    if (!videoController.value.isInitialized || videoProvider.isUploading) {
      return Scaffold(
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return SafeArea(
      child: Scaffold(
        body: Card(
          color: Colors.purple,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 20, 15, 0),
                  child: GestureDetector(
                    onTap: () async {
                      if (videoController.value.isPlaying) {
                        await videoController.pause();
                        setState(() {});
                      } else {
                        await videoController.play();
                        setState(() {});
                      }
                    },
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: videoDimensions().width,
                          height: videoDimensions().height,
                          child: VideoPlayer(videoController),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              VideoPreviewController(
                controller: videoController,
                onSendPressed: () async {
                  if (context.mounted) context.pop(); // closes the dialog
                  await videoProvider.uploadVideo(widget.videoFile);
                  if (context.mounted) context.pop(); // closes preview page
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    videoController.dispose();
    super.dispose();
  }
}
