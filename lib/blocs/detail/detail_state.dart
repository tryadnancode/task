import 'package:equatable/equatable.dart';
import '../../model/post.dart';

abstract class DetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DetailInitial extends DetailState {}

class DetailLoadInProgress extends DetailState {}

class DetailLoadSuccess extends DetailState {
  final Post post;
  DetailLoadSuccess(this.post);
  @override
  List<Object?> get props => [post];
}

class DetailLoadFailure extends DetailState {
  final String message;
  DetailLoadFailure(this.message);
  @override
  List<Object?> get props => [message];
}
