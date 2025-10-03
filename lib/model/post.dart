import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Post extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int userId;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String body;

  @HiveField(4)
  final bool isRead;

  @HiveField(5)
  final int timerDuration;

  @HiveField(6)
  final int timerRemaining;

   Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isRead = false,
    required this.timerDuration,
    required this.timerRemaining,
  });

  Post copyWith({
    bool? isRead,
    int? timerRemaining,
    int? timerDuration,
    String? body,
    String? title,
  }) {
    return Post(
      id: id,
      userId: userId,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      timerDuration: timerDuration ?? this.timerDuration,
      timerRemaining: timerRemaining ?? this.timerRemaining,
    );
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    final idVal = json['id'] as int;
    return Post(
      id: idVal,
      userId: json['userId'] ?? 0,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      isRead: false,
      timerDuration: 10,
      timerRemaining: 10,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'body': body,
  };
}
