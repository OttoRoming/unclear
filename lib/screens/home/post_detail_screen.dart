import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unclear/services/auth_service.dart';
import 'package:unclear/services/post_service.dart';
import 'package:unclear/widgets/marker_map.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _authService = AuthService();
  final _postService = PostService();
  late final _userId = _authService.currentUser!.uid;
  late final Stream<Post?> _postStream = _postService.streamPost(
    uid: _userId,
    postId: widget.postId,
  );

  Future<void> _toggleLike(Post post) async {
    try {
      await _postService.setLiked(
        uid: _userId,
        postId: post.id,
        liked: !post.likedByMe,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not update like.')));
    }
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home/explore');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Post?>(
      stream: _postStream,
      builder: (context, snapshot) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _goBack(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ),
            const SizedBox(height: 8),
            if (snapshot.hasError)
              const Text('Could not load post.')
            else if (snapshot.connectionState == ConnectionState.waiting)
              const Text('Loading post...')
            else if (snapshot.data == null)
              const Text('Post not found.')
            else
              _PostDetails(post: snapshot.data!, onToggleLike: _toggleLike),
          ],
        );
      },
    );
  }
}

class _PostDetails extends StatelessWidget {
  const _PostDetails({required this.post, required this.onToggleLike});

  final Post post;
  final ValueChanged<Post> onToggleLike;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(post.message, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('by ${post.authorName}', style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Row(
                spacing: 12,
                children: [
                  Text(
                    'Drink',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(child: Text(post.drink)),
                ],
              ),
            ),
            IconButton(
              tooltip: post.likedByMe ? 'Unlike' : 'Like',
              color: post.likedByMe ? theme.colorScheme.error : null,
              icon: Icon(
                post.likedByMe ? Icons.favorite : Icons.favorite_border,
              ),
              onPressed: () => onToggleLike(post),
            ),
            Text('${post.likeCount}'),
          ],
        ),
        if (post.location != null) ...[
          const SizedBox(height: 16),
          SizedBox(height: 240, child: MarkerMap(position: post.location!)),
        ],
      ],
    );
  }
}
