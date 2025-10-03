import 'dart:math';
import '../model/post.dart';
import '../services/api_services.dart';
import '../services/local_storage.dart';

class PostRepository {
  final ApiService api;
  final _rnd = Random();
  static const durations = [10, 20, 25];

  PostRepository({required this.api});

  Future<List<Post>> loadPosts() async {
    final local = LocalStorage.readAllPosts();
    if (local.isNotEmpty) return local;
    final fetched = await fetchAndStorePosts();
    return fetched;
  }

  Future<List<Post>> fetchAndStorePosts() async {
    final list = await api.fetchPosts();
    final assigned = list.map((p) {
      final choice = durations[_rnd.nextInt(durations.length)];
      return p.copyWith(timerDuration: choice, timerRemaining: choice);
    }).toList();
    await LocalStorage.savePosts(assigned);
    return assigned;
  }

  Future<void> backgroundSync(void Function(List<Post>)? onUpdated) async {
    try {
      final fresh = await api.fetchPosts();
      final assigned = fresh.map((p) {
        final existing = LocalStorage.box().get(p.id);
        if (existing != null) {
          return p.copyWith(
            timerDuration: existing.timerDuration,
            timerRemaining: existing.timerRemaining,
            isRead: existing.isRead,
            body: p.body,
            title: p.title,
          );
        } else {
          final duration = durations[_rnd.nextInt(durations.length)];
          return p.copyWith(timerDuration: duration, timerRemaining: duration);
        }
      }).toList();
      await LocalStorage.savePosts(assigned);
      if (onUpdated != null) onUpdated(assigned);
    } catch (e) {
      rethrow;
    }
  }

  Future<Post> fetchPostDetail(int id) async {
    final p = await api.fetchPostById(id);
    final existing = LocalStorage.box().get(id);
    final combined = existing != null
        ? p.copyWith(timerDuration: existing.timerDuration, timerRemaining: existing.timerRemaining, isRead: existing.isRead)
        : p.copyWith(timerDuration: durations[_rnd.nextInt(durations.length)], timerRemaining: durations[_rnd.nextInt(durations.length)]);
    await LocalStorage.updatePost(combined);
    return combined;
  }

  Future<void> markReadAndSave(Post p) async {
    final updated = p.copyWith(isRead: true, timerRemaining: p.timerRemaining);
    await LocalStorage.updatePost(updated);
  }

  Future<void> updateTimerRemaining(Post p, int remaining) async {
    final updated = p.copyWith(timerRemaining: remaining);
    await LocalStorage.updatePost(updated);
  }
}
