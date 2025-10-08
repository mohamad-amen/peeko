import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:peeko/core/app_router.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/features/auth/services/auth_service.dart';
import 'package:peeko/features/videos/models/video_model.dart';
import 'package:go_router/go_router.dart';
import 'package:peeko/features/videos/providers/videos_provider.dart';
import 'package:peeko/features/videos/widgets/peeko_icons.dart';
import 'package:peeko/features/comments/widgets/comments_section.dart';
import 'package:peeko/features/videos/widgets/play_pause_button.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

class VideoWidget extends StatefulWidget {
  const VideoWidget(
    this.videoData, {
    super.key,
    required this.onControllerInitialized,
  });

  final VideoModel videoData;
  final Function(VideoPlayerController controller) onControllerInitialized;

  @override
  State<VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<VideoWidget> with SingleTickerProviderStateMixin {
  late VideoPlayerController videoController;
  late AnimationController animController;
  late Animation<double> curvedAnimation;
  late int likesCount;
  late bool isLiked;

  List<Shadow> outlineShadows = const [Shadow(blurRadius: 5)];

  @override
  void initState() {
    super.initState();
    initializeVideo();
    initializeAnimation();
  }

  void initializeVideo() {
    isLiked = widget.videoData.isLiked;
    likesCount = widget.videoData.likesCount;

    videoController = VideoPlayerController.networkUrl(
      apiVideoUri(widget.videoData.videoKey),
    );

    videoController.initialize().then((value) async {
      setState(() {}); // Rebuild the widget to reflect the initialized state
      await videoController.setLooping(true);
      await videoController.play();
      log('video initialized');
      widget.onControllerInitialized(videoController);
    });
  }

  void initializeAnimation() {
    animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    TweenSequence<double> tweenSequence = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 100), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 100, end: 0), weight: 50),
    ]);

    curvedAnimation = CurvedAnimation(
      parent: animController,
      curve: Curves.slowMiddle,
    ).drive(tweenSequence);
  }

  Uri apiVideoUri(String videoKey) {
    return Uri(
      scheme: 'https',
      host: 'api-peeko.onrender.com',
      path: 'video/streamVideo/$videoKey',
    );
  }

  Uri clientVideoUri(String videoKey) {
    return Uri(
      scheme: 'https',
      host: 'peeko.netlify.app',
      path: 'video/$videoKey',
    );
  }

  void toggleLike() async {
    if (!getIt<AuthService>().isUserSignedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded),
              SizedBox(width: 10),
              Text(
                'Please sign in to like videos',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (isLiked) {
      likesCount--;
    } else {
      likesCount++;
    }
    isLiked = !isLiked;
    setState(() {});

    Map response = await getIt<APIService>().toggleLike(widget.videoData.videoKey);

    if (response['success']) {
      likesCount = response['newLikesCount'];

      if (response['operation'] == 'LIKE') {
        isLiked = true;
      } else {
        isLiked = false;
      }
      setState(() {});
    } else {
      if (isLiked) {
        likesCount--;
      } else {
        likesCount++;
      }
      isLiked = !isLiked;
      setState(() {});
    }
  }

  void openProfile() {
    if (Provider.of<VideosProvider>(context, listen: false).isProfileViewMode) return;

    videoController.pause();
    context.push(Routes.profilePage, extra: {'username': widget.videoData.publisherName});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            videoController.value.isPlaying ? videoController.pause() : videoController.play();
            setState(() {});
            animController.forward(from: 0);
          },
          child: IgnorePointer(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: videoController.value.size.width,
                height: videoController.value.size.height,
                child: VideoPlayer(videoController),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: PlayPauseButton(
            videoIsPlaying: videoController.value.isPlaying,
            animController: animController,
            curvedAnimation: curvedAnimation,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: VideoProgressIndicator(
            videoController,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              backgroundColor: Colors.transparent,
              playedColor: Colors.purple,
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          right: 10,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                iconSize: 35,
                icon: Icon(
                  PeekoIcons.like,
                  color: isLiked ? Colors.red : Colors.grey[200],
                  shadows: outlineShadows,
                ),
                onPressed: toggleLike,
              ),
              Text(
                likesCount.toString(),
                style: TextStyle(
                  fontSize: 20,
                  color: isLiked ? Colors.red : Colors.grey[200],
                  shadows: outlineShadows,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              IconButton(
                iconSize: 35,
                icon: Icon(
                  PeekoIcons.comment,
                  color: Colors.grey[200],
                  shadows: outlineShadows,
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => Comments(
                      widget.videoData,
                      onNewCommentsCountArrive: (newCount) {
                        widget.videoData.commentsCount = newCount;
                        setState(() {});
                        log('new comments count: $newCount');
                      },
                    ),
                    showDragHandle: true,
                    isScrollControlled: true,
                  );
                },
              ),
              Text(
                widget.videoData.commentsCount.toString(),
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.grey[200],
                  shadows: outlineShadows,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              IconButton(
                iconSize: 30,
                icon: Icon(
                  PeekoIcons.share,
                  color: Colors.grey[200],
                  shadows: outlineShadows,
                ),
                onPressed: () {
                  SharePlus.instance.share(
                    ShareParams(
                      uri: clientVideoUri(widget.videoData.videoKey),
                    ),
                  );
                },
              ),
              const SizedBox(
                height: 20,
              )
            ],
          ),
        ),
        Positioned(
          left: 15,
          bottom: 15,
          child: Row(
            children: [
              IconButton(
                onPressed: openProfile,
                style: IconButton.styleFrom(
                  overlayColor: Colors.transparent,
                  padding: EdgeInsets.all(0),
                ),
                icon: Icon(
                  Icons.account_circle_rounded,
                  size: 50,
                  shadows: outlineShadows,
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: openProfile,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.all(0),
                  minimumSize: Size.zero,
                  overlayColor: Colors.transparent,
                ),
                child: Text(
                  widget.videoData.publisherName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    shadows: outlineShadows,
                  ),
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  @override
  void dispose() {
    videoController.dispose();
    animController.dispose();
    super.dispose();
  }
}
