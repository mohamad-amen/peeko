import 'package:peeko/features/videos/models/video_model.dart';

class UserModel {
  String username;
  List<VideoModel> videos;
  int videosCount;
  int likesCount;
  int viewsCount;
  DateTime createdAt;
  DateTime updatedAt;

  UserModel({
    required this.username,
    required this.videos,
    required this.videosCount,
    required this.likesCount,
    required this.viewsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromMap(Map map) {
    return UserModel(
      username: map['username'],
      videos: map['videos'],
      videosCount: map['videosCount'],
      likesCount: map['likesCount'],
      viewsCount: map['viewsCount'],
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }
}
