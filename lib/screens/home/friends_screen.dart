import 'package:flutter/material.dart';
import 'package:unclear/services/user_service.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _userService = UserService();
  final _searchController = TextEditingController();
  List<UserSearchResult> _userResults = [];

  Future<void> _searchUsers() async {
    final users = await _userService.searchUsername(
      _searchController.text.trim(),
    );
    if (mounted) {
      setState(() => _userResults = users);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          decoration: const InputDecoration(labelText: 'Search username'),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _searchUsers(),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _searchUsers,
          icon: const Icon(Icons.search),
          label: const Text('Search'),
        ),
        const SizedBox(height: 24),
        for (final user in _userResults)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(user.username),
          ),
      ],
    );
  }
}
