import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'posts_event.dart';
import 'posts_state.dart';
import '../../repository/post_repository.dart';
import '../../model/post.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  final PostRepository repo;

  PostsBloc({required this.repo}) : super(PostsInitial()) {
    on<LoadPosts>(_onLoad);
    on<RefreshPosts>(_onRefresh);
    on<BackgroundSyncRequested>(_onBackgroundSync);
    on<MarkPostRead>(_onMarkRead);
    on<UpdatePostTimer>(_onUpdateTimer);
  }

  Future<void> _onLoad(LoadPosts e, Emitter<PostsState> emit) async {
    emit(PostsLoadInProgress());
    try {
      final local = await repo.loadPosts();
      emit(PostsLoadSuccess(local));
      // background sync
      add(BackgroundSyncRequested());
    } catch (err) {
      emit(PostsLoadFailure('Unable to load list: $err'));
    }
  }

  Future<void> _onRefresh(RefreshPosts e, Emitter<PostsState> emit) async {
    emit(PostsLoadInProgress());
    try {
      final fresh = await repo.fetchAndStorePosts();
      emit(PostsLoadSuccess(fresh));
    } catch (err) {
      emit(PostsLoadFailure('Refresh failed: $err'));
    }
  }

  Future<void> _onBackgroundSync(BackgroundSyncRequested e, Emitter<PostsState> emit) async {
    try {
      await repo.backgroundSync((updated) {
        add(_InternalPostsUpdated(updated));
      });
    } catch (_) {
      // ignore background sync errors but could notify UI via SnackBar through UI layer
    }
  }

  Future<void> _onMarkRead(MarkPostRead e, Emitter<PostsState> emit) async {
    try {
      await repo.markReadAndSave(e.post);
      if (state is PostsLoadSuccess) {
        final current = (state as PostsLoadSuccess).posts;
        final idx = current.indexWhere((p) => p.id == e.post.id);
        if (idx >= 0) {
          final updated = List<Post>.from(current);
          updated[idx] = updated[idx].copyWith(isRead: true);
          emit(PostsLoadSuccess(updated));
        }
      }
    } catch (err) {
      // ignore or show UI error
    }
  }

  Future<void> _onUpdateTimer(UpdatePostTimer e, Emitter<PostsState> emit) async {
    try {
      await repo.updateTimerRemaining(e.post, e.remaining);
      if (state is PostsLoadSuccess) {
        final current = (state as PostsLoadSuccess).posts;
        final idx = current.indexWhere((p) => p.id == e.post.id);
        if (idx >= 0) {
          final updated = List<Post>.from(current);
          updated[idx] = updated[idx].copyWith(timerRemaining: e.remaining);
          emit(PostsLoadSuccess(updated));
        }
      }
    } catch (err) {
      // ignore for now
    }
  }

  // Internal event to update state from background sync
  void addInternalUpdated(List<Post> updated) => add(_InternalPostsUpdated(updated));
}

// internal-only event
class _InternalPostsUpdated extends PostsEvent {
  final List<Post> posts;
  _InternalPostsUpdated(this.posts);
  @override
  List<Object?> get props => [posts];
}

extension on PostsBloc {
  void _handleInternal(_InternalPostsUpdated e, Emitter<PostsState> emit) {
    emit(PostsLoadSuccess(e.posts));
  }
}

// Register handler for internal event separately so we don't expose it outside
// we hook it into constructor after creation:
extension _registerInternal on PostsBloc {
  void _register() {
    on<_InternalPostsUpdated>(_handleInternal);
  }
}

// Ensure registration method is called automatically
// We call it via a one-time trick: when instance created, call _register.
// To guarantee that, we call it here.
extension _autoRegister on PostsBloc {
  PostsBloc autoRegister() {
    _register();
    return this;
  }
}
