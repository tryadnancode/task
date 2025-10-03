import 'package:hive_flutter/hive_flutter.dart';
import '../model/post.dart';
import '../model/post_adapter.dart';

class LocalStorage {
  static const boxName = 'posts_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(PostAdapter());
    await Hive.openBox<Post>(boxName);
  }

  static Box<Post> box() => Hive.box<Post>(boxName);

  static List<Post> readAllPosts() {
    final b = box();
    return b.values.toList();
  }

  static Future<void> savePosts(List<Post> posts) async {
    final b = box();
    final Map<dynamic, Post> storeMap = {for (var p in posts) p.id: p};
    await b.putAll(storeMap);
  }

  static Future<void> updatePost(Post post) async {
    final b = box();
    await b.put(post.id, post);
  }

  static Future<void> clearAll() async {
    final b = box();
    await b.clear();
  }
}
