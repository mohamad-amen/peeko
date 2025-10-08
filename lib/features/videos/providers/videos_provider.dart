import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/features/videos/models/video_model.dart';

class VideosProvider extends ChangeNotifier {
  final APIService _apiService = getIt<APIService>();

  List<VideoModel> videos = [];
  int currentVideoIndex;
  bool isProfileViewMode;

  int? videoIndexToAnimate;
  bool isUploading = false;

  VideosProvider({
    List<VideoModel>? videos,
    this.currentVideoIndex = 0,
    this.isProfileViewMode = false,
  }) : videos = videos ?? [] {
    if (!isProfileViewMode) {
      fetchNewVideos();
    }
  }

  Future<void> uploadVideo(File videoFile) async {
    isUploading = true;
    notifyListeners();

    Map response = await getIt<APIService>().uploadVideo(videoFile);

    if (!response['success']) return;

    VideoModel model = VideoModel.fromMap(
      response['videoDocument'],
      isLiked: false,
    );

    isUploading = false;
    videoIndexToAnimate = addToVideosList(model, makeItNext: true);
    notifyListeners();
  }

  void animatedToVideo() {
    videoIndexToAnimate = null;
  }

  void setIndex(int index) {
    currentVideoIndex = index;
  }

  void tryAddingNewVideos() {
    if (isProfileViewMode) return;

    if (currentVideoIndex >= videos.length - 6) {
      log('will add new videos');
      fetchNewVideos();
    }
  }

  Future<void> fetchNewVideos() async {
    Map? response = await getIt<APIService>().getVideosData();

    if (!response['success']) {
      log('Error fetching new videos data');
      return;
    }

    List videoDocuments = response['videoDocuments'];

    for (int i = 0; i < videoDocuments.length; i++) {
      VideoModel model = await fetchVideoByKey(videoDocuments[i]['videoKey']);

      addToVideosList(model);
    }
  }

  Future<VideoModel> fetchVideoByKey(String videoKey) async {
    Map response = await _apiService.getSingleVideoData(videoKey);

    Map videoData = response['videoDocument'];
    bool isLiked = response['isLiked'];

    return VideoModel.fromMap(videoData, isLiked: isLiked);
  }

  int addToVideosList(VideoModel model, {bool makeItNext = false}) {
    int index;

    if (makeItNext) {
      index = currentVideoIndex + 1;
      videos.insert(index, model);
    } else {
      index = videos.length;
      videos.add(model);
    }

    notifyListeners();

    log(
      'new video was added at index $index,'
      ' videos count: ${videos.length}',
    );

    return index;
  }

  void handleDeepLinkVideo(String videoKey) async {
    log('handling deep link video with key: $videoKey');

    try {
      VideoModel model = await fetchVideoByKey(videoKey);
      videoIndexToAnimate = addToVideosList(model, makeItNext: true);
      notifyListeners();
    } catch (e) {
      log('Error fetching deep link video: $e');
    }
  }

  void removeCurrentVideo() {
    videos.removeAt(currentVideoIndex);
    notifyListeners();
  }
}
