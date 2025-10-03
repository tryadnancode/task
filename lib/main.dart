import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task/services/api_services.dart';
import 'blocs/list/posts_bloc.dart';
import 'services/local_storage.dart';
import 'repository/post_repository.dart';
import 'screens/post_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorage.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final repo = PostRepository(api: ApiService());
  MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final postsBloc = PostsBloc(repo: repo);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: PostListScreen(repo: repo, postsBloc: postsBloc),
    );
  }
}
