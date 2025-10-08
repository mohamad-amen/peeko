import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:peeko/core/app_router.dart';
import 'package:peeko/features/videos/models/video_model.dart';

class ProfileVideoItem extends StatelessWidget {
  final List<VideoModel> videosList;
  final int videoIndex;

  const ProfileVideoItem({super.key, required this.videosList, required this.videoIndex});

  String apiVideoThumbnail(String videoKey) {
    return 'https://api-peeko.onrender.com/video/streamThumbnail/$videoKey';
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1 / 2,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: InkWell(
          onTap: () {
            context.push(
              Routes.profileVideoFeedPage,
              extra: {
                'videos': videosList,
                'index': videoIndex,
              },
            );
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 0.5),
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(apiVideoThumbnail(videosList[videoIndex].videoKey)),
                // fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
