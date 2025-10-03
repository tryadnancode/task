import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/screens/post_detail_screen.dart';
import '../blocs/list/posts_bloc.dart';
import '../blocs/list/posts_event.dart';
import '../blocs/list/posts_state.dart';
import '../model/post.dart';
import '../repository/post_repository.dart';
import '../widgets/post_list_item.dart';
import '../blocs/detail/detail_bloc.dart';
import '../blocs/detail/detail_event.dart';

class PostListScreen extends StatefulWidget {
  final PostRepository repo;
  final PostsBloc postsBloc;
  const PostListScreen({super.key, required this.repo, required this.postsBloc});

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  @override
  void initState() {
    super.initState();
    widget.postsBloc.add(LoadPosts());
  }

  Future<void> _onUpdateTimer(Post post, int remaining) async {
    widget.postsBloc.add(UpdatePostTimer(post, remaining));
  }

  Future<void> _onTapPost(Post post) async {
    widget.postsBloc.add(MarkPostRead(post));
    final detailBloc = DetailBloc(repo: widget.repo);
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) {
      return BlocProvider<DetailBloc>.value(
        value: detailBloc..add(LoadDetail(post.id)),
        child: PostDetailScreen(postId: post.id),
      );
    }));
  }

  Future<void> _onMarkRead(Post post) async {
    widget.postsBloc.add(MarkPostRead(post));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.postsBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Task'),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () {
                widget.postsBloc.add(RefreshPosts());
              },
            )
          ],
        ),
        body: BlocConsumer<PostsBloc, PostsState>(
          listener: (context, state) {
            if (state is PostsLoadFailure) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is PostsLoadInProgress || state is PostsInitial) {
              return Center(child: CircularProgressIndicator());
            } else if (state is PostsLoadFailure) {
              return Center(child: Text(state.message));
            } else if (state is PostsLoadSuccess) {
              final posts = state.posts;
              return RefreshIndicator(
                onRefresh: () async {
                  widget.postsBloc.add(RefreshPosts());
                },
                child: ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, i) {
                    final p = posts[i];
                    return PostListItem(
                      post: p,
                      onTap: (post) => _onTapPost(post),
                      onUpdateTimer: (post, remaining) => _onUpdateTimer(post, remaining),
                      onMarkRead: (post) => _onMarkRead(post),
                    );
                  },
                ),
              );
            } else {
              return Center(child: Text('Unknown state'));
            }
          },
        ),
      ),
    );
  }
}
