import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/features/profile/models/user_model.dart';
import 'package:peeko/features/videos/models/video_model.dart';

class ProfileRepository {
  final APIService _apiService;

  ProfileRepository(this._apiService);

  Future<UserModel> fetchUserData(String username) async {
    final Map userData = await _apiService.getUser(username);
    if (!userData['success']) throw Exception('Failed to fetch user data');

    int videosCount = (userData['videoDocuments'] as List).length;
    List<VideoModel> videos = await fetchUserVideos(userData['videoDocuments']);
    DateTime createdAt = DateTime.parse(userData['userDocument']['createdAt']);
    DateTime updatedAt = DateTime.parse(userData['userDocument']['updatedAt']);

    return UserModel(
      username: username,
      videos: videos,
      videosCount: videosCount,
      likesCount: userData['totalLikes'],
      viewsCount: userData['totalViews'],
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // i fetch videos again because user data doesnt contain all video info needed
  Future<List<VideoModel>> fetchUserVideos(List rawVideoDocuments) async {
    final List<VideoModel> videoModels = [];

    for (Map video in rawVideoDocuments) {
      Map response = await _apiService.getSingleVideoData(video['videoKey']);

      if (!response['success']) throw Exception('Failed to fetch video data');

      Map videoData = response['videoDocument'];
      bool isLiked = response['isLiked'];

      videoModels.add(VideoModel.fromMap(videoData, isLiked: isLiked));
    }
    return videoModels;
  }
}
