import 'dart:io';

import 'package:go_router/go_router.dart';
import 'package:peeko/features/auth/pages/activation_page.dart';
import 'package:peeko/features/profile/pages/profile_page.dart';
import 'package:peeko/features/videos/models/video_model.dart';
import 'package:peeko/features/videos/pages/video_feed_page.dart';
import 'package:peeko/features/auth/pages/auth_page.dart';
import 'package:peeko/features/videos/pages/video_preview.dart';
import 'package:peeko/features/videos/providers/videos_provider.dart';
import 'package:provider/provider.dart';

class Routes {
  static const authPage = '/AuthPage';
  static const activationPage = '$authPage/ActivationPage';

  static const videoFeedPage = '/VideoFeedPage';
  static const profilePage = '$videoFeedPage/ProfilePage';
  static const videoPreviewPage = '$videoFeedPage/VideoPreviewPage';

  static const profileVideoFeedPage = '$profilePage/ProfileVideoFeedPage';
}

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: Routes.videoFeedPage,
    routes: [
      GoRoute(
        path: Routes.videoFeedPage,
        builder: (context, state) {
          String? videoKey = state.uri.queryParameters['videoKey'];

          if (videoKey != null) {
            Provider.of<VideosProvider>(context, listen: false).handleDeepLinkVideo(videoKey);
          }

          return VideoFeedPage();
        },
      ),
      GoRoute(
        path: Routes.authPage,
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: Routes.profilePage,
        builder: (context, state) {
          Map? args = state.extra as Map?;
          if (args?['username'] == null) {
            throw Exception(
              '"username" parameter is required, pass it via (extra) property as map',
            );
          }

          String username = (state.extra as Map)['username'];
          return ProfilePage(username: username);
        },
      ),
      GoRoute(
        path: Routes.profileVideoFeedPage,
        builder: (context, state) {
          Map? args = state.extra as Map?;
          List<VideoModel> userVideos =
              args?['videos'] as List<VideoModel>; // list of all videos of the user
          int index = args?['index'] as int; // index of the clicked video

          if (args?['videos'] == null || args?['index'] == null) {
            throw Exception(
              '"videos" and "index" parameters are required, pass them via (extra) property as map',
            );
          }

          return ChangeNotifierProvider(
            create: (context) => VideosProvider(
              videos: userVideos,
              currentVideoIndex: index,
              isProfileViewMode: true,
            ),
            child: const VideoFeedPage(),
          );
        },
      ),
      GoRoute(
        path: Routes.videoPreviewPage,
        builder: (context, state) {
          Map? args = state.extra as Map?;

          if (args?['videoFile'] == null) {
            throw Exception(
              '"videoFile" parameter is required, pass it via (extra) property as map',
            );
          }

          File videoFile = (state.extra as Map)['videoFile'];
          return VideoPreview(videoFile: videoFile);
        },
      ),
      GoRoute(
        path: Routes.activationPage,
        builder: (context, state) {
          Map? userDataResponse = (state.extra as Map?)?['userDataResponse'];

          if (userDataResponse == null) {
            throw Exception(
              '"userDataResponse" parameter is required, pass it via (extra) property as map',
            );
          }

          return ActivationPage(userDataResponse: userDataResponse);
        },
      ),
    ],
    redirect: (context, state) {
      if (state.uri.pathSegments[0] == 'video') {
        // Deep link handling
        // handled link format: https://peeko.netlify.app/video/:videoKey
        final videoKey = state.uri.pathSegments[1];
        return '${Routes.videoFeedPage}?videoKey=$videoKey';
      }

      return null;
    },
    debugLogDiagnostics: true,
  );
}
