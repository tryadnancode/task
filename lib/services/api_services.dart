import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/post.dart';

class ApiService {
  static const base = 'https://jsonplaceholder.typicode.com';

  Future<List<Post>> fetchPosts() async {
    final url = Uri.parse('$base/posts');
    print('Fetching list from $url');
    final res = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'User-Agent': 'FlutterApp/1.0', //
      },
    ).timeout(const Duration(seconds: 10));
    print('Response status: ${res.statusCode}');
    final decoded = jsonDecode(res.body);
    final prettyJson = const JsonEncoder.withIndent('  ').convert(decoded);
    printFull('Pretty JSON:\n$prettyJson');
    if (res.statusCode == 200) {
      final List<dynamic> arr = jsonDecode(res.body) as List<dynamic>;
      return arr.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      print('Failed to fetch list: ${res.statusCode}');
      throw Exception('Failed to fetch list: ${res.statusCode}');
    }
  }

  Future<Post> fetchPostById(int id) async {
    final url = Uri.parse('$base/posts/$id');
    print('Fetching post $id from $url');
    final res = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'User-Agent': 'FlutterApp/1.0',
      },
    ).timeout(const Duration(seconds: 10));
    print('Response status: ${res.statusCode}');
    final decoded = jsonDecode(res.body);
    final prettyJson = const JsonEncoder.withIndent('  ').convert(decoded);
    printFull('Pretty JSON:\n$prettyJson');
    if (res.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(res.body) as Map<String, dynamic>;
      return Post.fromJson(json);
    } else {
      throw Exception('Failed to fetch post $id: ${res.statusCode}');
    }
  }
  void printFull(String text, [int chunkSize = 800]) {
    for (var i = 0; i < text.length; i += chunkSize) {
      final chunk = text.substring(i, i + chunkSize > text.length ? text.length : i + chunkSize);
      print(chunk);
    }
  }

}
