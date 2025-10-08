import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:peeko/core/app_router.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/core/services/local_storage_service.dart';
import 'package:peeko/features/auth/services/auth_service.dart';
import 'package:peeko/features/videos/models/video_model.dart';
import 'package:peeko/features/videos/services/media_service.dart';
import 'package:video_player/video_player.dart';

class MainDialog extends StatefulWidget {
  const MainDialog({
    required this.videoData,
    required this.removeVideoFromUI,
    required this.videoController,
    required this.isProfileViewMode,
    super.key,
  });

  final VideoModel videoData;
  final Function removeVideoFromUI;
  final VideoPlayerController? videoController;
  final bool isProfileViewMode;

  @override
  State<MainDialog> createState() => _MainDialogState();
}

class _MainDialogState extends State<MainDialog> {
  AuthService authService = getIt<AuthService>();
  String? username = getIt<LocalStorageService>().userData?['username'];

  bool isDeleting = false;

  /// deletes video from server
  /// shows snackbar for success or failure
  /// calls [removeVideoFromUI()] callback after successful remove
  Future<void> deleteVideo(void Function(void Function()) setState) async {
    isDeleting = true;
    setState(() {});

    Map response = await getIt<APIService>().deleteVideo(widget.videoData.videoKey);

    if (!response['success'] && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded),
              SizedBox(width: 10),
              Text('Sorry, something went wrong', style: TextStyle(color: Colors.white)),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    widget.removeVideoFromUI();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_rounded),
              SizedBox(width: 10),
              Text('Video Was Deleted Successfully', style: TextStyle(color: Colors.white)),
            ],
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<File?> pickVideo({required bool isFromGallery}) async {
    MediaService mediaService = getIt<MediaService>();
    return await mediaService.pickVideo(fromGallery: isFromGallery);
  }

  @override
  Widget build(BuildContext parentContext) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        ElevatedButton(
          onPressed: () {
            if (authService.isUserSignedIn) {
              showDialog(
                context: context,
                builder: (dialogContext) => SimpleDialog(
                  title: const Text('Are you sure you want to sign out?'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: ElevatedButton(
                        onPressed: () async {
                          dialogContext.pop();
                          context.pop();

                          await authService.signOutLocally();

                          if (mounted) {
                            widget.videoController?.pause();
                            context.push(Routes.authPage);
                          }
                        },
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
            } else {
              context.pop();
              widget.videoController?.pause();
              context.push(Routes.authPage);
            }
          },
          child: authService.isUserSignedIn ? const Text('Signout') : const Text('Signin'),
        ),
        Visibility(
          visible: authService.isUserSignedIn && !widget.isProfileViewMode,
          child: ElevatedButton(
            onPressed: () {
              parentContext.pop();

              showDialog(
                context: parentContext,
                builder: (childContext) {
                  return SimpleDialog(
                    contentPadding: const EdgeInsets.all(20),
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          widget.videoController?.pause();

                          File? videoFile = await pickVideo(isFromGallery: false);

                          if (videoFile == null) return;

                          if (childContext.mounted) {
                            childContext.push(
                              Routes.videoPreviewPage,
                              extra: {'videoFile': videoFile},
                            );

                            childContext.pop();
                          }
                        },
                        child: const Text('From Camera'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          widget.videoController?.pause();

                          File? videoFile = await pickVideo(isFromGallery: true);

                          if (videoFile == null) return;

                          if (childContext.mounted) {
                            childContext.push(
                              Routes.videoPreviewPage,
                              extra: {'videoFile': videoFile},
                            );

                            childContext.pop();
                          }
                        },
                        child: const Text('From Gallery'),
                      ),
                    ],
                  );
                },
              );
            },
            child: const Text('Upload Video'),
          ),
        ),
        Visibility(
          visible: widget.videoData.publisherName == username,
          child: ElevatedButton(
            onPressed: () {
              showDialog(
                context: parentContext,
                builder: (childContext) => SimpleDialog(
                  title: const Text('Are you sure you want to delete this video?'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await deleteVideo(setState);
                          if (parentContext.mounted && childContext.mounted) {
                            childContext.pop();
                            parentContext.pop();
                          }
                        },
                        style: ButtonStyle(
                          backgroundColor: isDeleting ? WidgetStateProperty.all(Colors.grey) : null,
                        ),
                        icon: isDeleting
                            ? const SizedBox(
                                height: 15,
                                width: 15,
                                child: CircularProgressIndicator(),
                              )
                            : const SizedBox(),
                        label: const Text('yes'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: ElevatedButton(
                        onPressed: () => parentContext.pop(),
                        child: const Text('no'),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Delete Video'),
          ),
        ),
      ],
    );
  }
}
