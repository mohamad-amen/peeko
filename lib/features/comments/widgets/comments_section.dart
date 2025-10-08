import 'package:flutter/material.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/features/auth/services/auth_service.dart';
import 'package:peeko/features/comments/models/comment_model.dart';
import 'package:go_router/go_router.dart';
import 'package:peeko/features/videos/models/video_model.dart';
import 'package:peeko/features/comments/widgets/comment_widget.dart';

class Comments extends StatefulWidget {
  const Comments(this.videoInfo, {super.key, required this.onNewCommentsCountArrive});

  final VideoModel videoInfo;
  final Function(int newCount) onNewCommentsCountArrive;

  @override
  State<Comments> createState() => _CommentsState();
}

class _CommentsState extends State<Comments> {
  TextEditingController commentController = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool isPosting = false;
  List<CommentModel>? commentsList;

  OutlineInputBorder notFocused = const OutlineInputBorder(
    borderSide: BorderSide(color: Colors.grey),
  );
  OutlineInputBorder focused = const OutlineInputBorder(
    borderSide: BorderSide(color: Colors.purpleAccent),
  );

  Future<void> _getComments() async {
    Map response = await getIt<APIService>().getComments(widget.videoInfo.videoKey);

    List commentDocuments = response['commentDocuments'];

    widget.onNewCommentsCountArrive(commentDocuments.length);

    commentsList = List.generate(
      commentDocuments.length,
      (index) {
        return CommentModel.fromMap(commentDocuments[index]);
      },
    );

    if (mounted) setState(() {});
  }

  void _postComment() async {
    String videoKey = widget.videoInfo.videoKey;
    String commentText = commentController.text.trim();

    if (commentText == '') return;

    setState(() {
      isPosting = true;
      focusNode.unfocus();
    });

    Map response = await getIt<APIService>().comment(videoKey, commentText);

    if (response['success']) {
      await _getComments();
      commentController.clear();
      showSuccessSnackBar();
    } else {
      showErrorDialog(response);
    }

    setState(() {
      isPosting = false;
    });
  }

  void showSuccessSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_rounded),
            SizedBox(width: 10),
            Text(
              'Comment was posted successfully',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  void showErrorDialog(Map response) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Center(child: Text('Error')),
          content: Center(
            heightFactor: 1,
            child: SelectableText(response['error']),
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('ok'),
              ),
            )
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _getComments();
  }

  @override
  Widget build(BuildContext context) {
    bool isUserSignedIn = getIt<AuthService>().isUserSignedIn;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 3 / 4,
      child: Scaffold(
        body: commentsList == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            enabled: isUserSignedIn && !isPosting,
                            focusNode: focusNode,
                            controller: commentController,
                            decoration: InputDecoration(
                              enabledBorder: notFocused,
                              focusedBorder: focused,
                              disabledBorder: notFocused,
                              hintText: isUserSignedIn ? '' : 'Please sign in to comment',
                              contentPadding: const EdgeInsets.fromLTRB(10, 15, 5, 15),
                            ),
                            onSubmitted: (text) {
                              if (!isPosting) _postComment();
                            },
                          ),
                        ),
                        const SizedBox(width: 5),
                        SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: !isPosting && isUserSignedIn ? _postComment : null,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              side: BorderSide(color: isUserSignedIn ? Colors.purple : Colors.grey),
                            ),
                            child: isPosting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(),
                                  )
                                : const Icon(Icons.send),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: commentsList!.isEmpty
                          ? const Center(child: Text('Be the first to comment'))
                          : ListView.builder(
                              itemCount: commentsList!.length,
                              itemBuilder: (context, index) {
                                return Comment(
                                  commentInfo: commentsList![index],
                                  onCommentDeleted: () async {
                                    await _getComments();
                                  },
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
