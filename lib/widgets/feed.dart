import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '/services/auth_service.dart';
import '/services/post_service.dart';

class Feed extends StatefulWidget {
  const Feed({super.key});

  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  late final _authService = AuthService();
  late final _postService = PostService();
  late final _userId = _authService.currentUser!.uid;

  late final Stream<List<Post>> _postsStream = _postService.streamPosts(
    _userId,
  );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Post>>(
      stream: _postsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text("Could not load posts.");
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Text("Loading posts...");
        }

        final posts = snapshot.data ?? [];
        if (posts.isEmpty) {
          return Text("No posts yet.");
        }

        final theme = Theme.of(context);

        return ListView.separated(
          // https://stackoverflow.com/questions/57893006/is-it-impossible-to-have-listview-inside-singlechildscrollview
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, i) {
            final post = posts[i];

            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                post.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                'by ${post.authorName}',
                style: theme.textTheme.bodySmall,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/home/explore/post/${post.id}'),
            );
          },
          separatorBuilder: (_, _) => Divider(),
          itemCount: posts.length,
        );
      },
    );
  }
}
