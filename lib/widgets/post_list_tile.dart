import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unclear/services/post_service.dart';

class PostListTile extends StatelessWidget {
  const PostListTile({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(post.message, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('by ${post.authorName}', style: theme.textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go('/home/explore/post/${post.id}'),
    );
  }
}
