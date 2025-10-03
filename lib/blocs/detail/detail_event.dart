import 'package:equatable/equatable.dart';

abstract class DetailEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadDetail extends DetailEvent {
  final int postId;
  LoadDetail(this.postId);
  @override
  List<Object?> get props => [postId];
}
