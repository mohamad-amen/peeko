import 'package:keep_screen_on/keep_screen_on.dart';
import 'package:flutter/material.dart';
import 'package:peeko/features/videos/widgets/main_dialog.dart';
import 'package:peeko/features/videos/widgets/video_widget.dart';
import 'package:provider/provider.dart';
import 'package:peeko/features/videos/providers/videos_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

class VideoFeedPage extends StatefulWidget {
  const VideoFeedPage({super.key});

  @override
  State<VideoFeedPage> createState() => VideoFeedPageState();
}

class VideoFeedPageState extends State<VideoFeedPage> {
  late VideosProvider provider;
  late PageController scrollController;
  VideoPlayerController? videoController;

  void animateToVideo(int index) {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      scrollController.animateToPage(
        index,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
    });
  }

  void removeCurrentVideo() {
    provider.removeCurrentVideo();
    animateToVideo(provider.currentVideoIndex + 1);
  }

  @override
  void initState() {
    KeepScreenOn.turnOn();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<VideosProvider>(context);
    scrollController = PageController(initialPage: provider.currentVideoIndex);
    int? videoIndexToAnimate = provider.videoIndexToAnimate;

    if (videoIndexToAnimate != null) {
      animateToVideo(videoIndexToAnimate);
      provider.animatedToVideo();
    }

    return Stack(
      children: [
        Scaffold(
          resizeToAvoidBottomInset: false, // to avoid moving buttons with keyboard
          body: Builder(
            builder: (context) {
              if (provider.videos.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              return PageView.builder(
                scrollDirection: Axis.vertical,
                physics: const ClampingScrollPhysics(),
                controller: scrollController,
                itemCount: provider.videos.length,
                onPageChanged: (index) {
                  provider.setIndex(index);
                  provider.tryAddingNewVideos();
                },
                itemBuilder: (context, index) {
                  return VideoWidget(
                    provider.videos[index],
                    onControllerInitialized: (controller) {
                      videoController = controller;
                    },
                  );
                },
              );
            },
          ),
          floatingActionButton: Visibility(
            visible: provider.videos.isNotEmpty,
            child: IconButton(
              onPressed: () {
                if (videoController == null) return;

                showDialog(
                  context: context,
                  builder: (dialogContext) {
                    // we should pass provider data here.
                    // because dialogues are created as branches from root in widget tree,
                    // and if i wanted to create new separated provider,
                    // the dialogue would still access the main provider

                    return MainDialog(
                      videoData: provider.videos[provider.currentVideoIndex],
                      removeVideoFromUI: removeCurrentVideo,
                      videoController: videoController,
                      isProfileViewMode: provider.isProfileViewMode,
                    );
                  },
                );
              },
              icon: const Icon(
                Icons.more_vert_outlined,
                shadows: [Shadow(blurRadius: 5)],
              ),
              iconSize: 35,
            ),
          ),

          floatingActionButtonLocation: FloatingActionButtonLocation.miniEndTop,
        ),
        Visibility(
          visible: provider.videos.isNotEmpty && !(ModalRoute.of(context)?.isFirst ?? false),
          child: SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                onPressed: () => context.pop(),
                iconSize: 35,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  shadows: [Shadow(blurRadius: 5)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    KeepScreenOn.turnOff();
    scrollController.dispose();
    super.dispose();
  }
}
