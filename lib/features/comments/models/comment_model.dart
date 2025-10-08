import 'dart:convert';

class CommentModel {
  CommentModel({
    required this.commentId,
    required this.commentorId,
    required this.commentorUsername,
    required this.commentText,
  });

  String commentId;
  String commentorId;
  String commentorUsername;
  String commentText;

  @override
  String toString() {
    Map commentInfo = {
      '_id': commentId,
      'commentor': {'_id': commentorId, 'username': commentorUsername},
      'comment': commentText
    };
    return jsonEncode(commentInfo);
  }

  static CommentModel fromMap(Map commentInfo) {
    return CommentModel(
      commentId: commentInfo['_id'],
      commentorId: commentInfo['commentor']['_id'],
      commentorUsername: commentInfo['commentor']['username'],
      commentText: commentInfo['comment'],
    );
  }
}
