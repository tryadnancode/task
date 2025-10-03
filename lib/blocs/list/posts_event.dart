import 'package:equatable/equatable.dart';
import '../../model/post.dart';

abstract class PostsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadPosts extends PostsEvent {}

class RefreshPosts extends PostsEvent {}

class BackgroundSyncRequested extends PostsEvent {}

class MarkPostRead extends PostsEvent {
  final Post post;
  MarkPostRead(this.post);
  @override
  List<Object?> get props => [post];
}

class UpdatePostTimer extends PostsEvent {
  final Post post;
  final int remaining;
  UpdatePostTimer(this.post, this.remaining);
  @override
  List<Object?> get props => [post, remaining];
}
