import 'package:flutter_bloc/flutter_bloc.dart';
import 'detail_event.dart';
import 'detail_state.dart';
import '../../repository/post_repository.dart';

class DetailBloc extends Bloc<DetailEvent, DetailState> {
  final PostRepository repo;
  DetailBloc({required this.repo}) : super(DetailInitial()) {
    on<LoadDetail>(_onLoad);
  }

  Future<void> _onLoad(LoadDetail e, Emitter<DetailState> emit) async {
    emit(DetailLoadInProgress());
    try {
      final post = await repo.fetchPostDetail(e.postId);
      emit(DetailLoadSuccess(post));
    } catch (err) {
      emit(DetailLoadFailure('Failed to load detail: $err'));
    }
  }
}
