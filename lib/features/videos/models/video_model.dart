class VideoModel {
  VideoModel({
    required this.publisherName,
    required this.videoKey,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
  });

  String publisherName;
  String videoKey;
  int likesCount;
  int commentsCount;
  bool isLiked;

  static VideoModel fromMap(Map map, {required bool isLiked}) {
    return VideoModel(
      publisherName: map['uploader']['username'],
      videoKey: map['videoKey'],
      likesCount: map['likesCount'],
      commentsCount: map['commentsCount'],
      isLiked: isLiked,
    );
  }
}
