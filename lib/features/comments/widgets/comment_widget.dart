import 'package:flutter/material.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/core/services/local_storage_service.dart';
import 'package:peeko/features/comments/models/comment_model.dart';

class Comment extends StatefulWidget {
  const Comment({super.key, required this.commentInfo, required this.onCommentDeleted});

  final CommentModel commentInfo;
  final Function onCommentDeleted;

  @override
  State<Comment> createState() => _CommentState();
}

class _CommentState extends State<Comment> {
  bool isDeleting = false;

  void _deleteComment() async {
    setState(() {
      isDeleting = true;
    });

    await getIt<APIService>().deleteComment(widget.commentInfo.commentId);

    await widget.onCommentDeleted();

    setState(() {
      isDeleting = false;
      showSuccessSnackBar();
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
              'Comment was deleted successfully',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? username = getIt<LocalStorageService>().userData?['username'];

    return Card(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.grey[850]!,
                const Color.fromARGB(255, 20, 20, 20),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(5),
                    child: Icon(Icons.account_circle_rounded),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(5),
                    child: Text(widget.commentInfo.commentorUsername),
                  ),
                  const Spacer(),
                  Visibility(
                    visible: widget.commentInfo.commentorUsername == username,
                    child: IconButton(
                      onPressed: _deleteComment,
                      icon: isDeleting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.red,
                              ),
                            )
                          : const Icon(Icons.delete),
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              Card(
                color: const Color.fromARGB(255, 30, 30, 30),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SelectableText(
                    widget.commentInfo.commentText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
