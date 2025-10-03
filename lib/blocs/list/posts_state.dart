import 'package:equatable/equatable.dart';
import '../../model/post.dart';

abstract class PostsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PostsInitial extends PostsState {}

class PostsLoadInProgress extends PostsState {}

class PostsLoadSuccess extends PostsState {
  final List<Post> posts;
  PostsLoadSuccess(this.posts);
  @override
  List<Object?> get props => [posts];
}

class PostsLoadFailure extends PostsState {
  final String message;
  PostsLoadFailure(this.message);
  @override
  List<Object?> get props => [message];
}
