class CommunityPost {
  final String id;
  final String title;
  final String content;
  final String category; // '물품 요청', '나눔', '정보'
  final DateTime writeTime;
  final String authorName;
  final int likes;
  final int commentsCount;

  CommunityPost({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.writeTime,
    required this.authorName,
    this.likes = 0,
    this.commentsCount = 0,
  });

  CommunityPost copyWith({
    String? id,
    String? title,
    String? content,
    String? category,
    DateTime? writeTime,
    String? authorName,
    int? likes,
    int? commentsCount,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      writeTime: writeTime ?? this.writeTime,
      authorName: authorName ?? this.authorName,
      likes: likes ?? this.likes,
      commentsCount: commentsCount ?? this.commentsCount,
    );
  }
}
