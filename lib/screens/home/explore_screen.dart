import 'dart:async';

import 'package:flutter/material.dart';
import 'package:unclear/services/post_service.dart';
import 'package:unclear/widgets/feed.dart';
import 'package:unclear/widgets/post_list_tile.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  final _postService = PostService();

  Timer? _debounce;
  int _searchGeneration = 0;
  String _query = '';
  bool _searching = false;
  String? _searchError;
  List<Post> _results = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();

    if (query.isEmpty) {
      _searchGeneration++;
      setState(() {
        _query = '';
        _searching = false;
        _searchError = null;
        _results = [];
      });
      return;
    }

    final generation = ++_searchGeneration;
    setState(() {
      _query = query;
      _searching = true;
      _searchError = null;
    });
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => _runSearch(query, generation),
    );
  }

  void _onSubmitted(String value) {
    _debounce?.cancel();
    final query = value.trim();
    final generation = ++_searchGeneration;

    if (query.isEmpty) {
      setState(() {
        _query = '';
        _searching = false;
        _searchError = null;
        _results = [];
      });
      return;
    }

    setState(() {
      _query = query;
      _searching = true;
      _searchError = null;
    });
    _runSearch(query, generation);
  }

  Future<void> _runSearch(String query, int generation) async {
    try {
      final results = await _postService.searchPosts(query);
      if (!mounted || generation != _searchGeneration) {
        return;
      }
      setState(() {
        _results = results;
        _searching = false;
      });
    } catch (_) {
      if (!mounted || generation != _searchGeneration) {
        return;
      }
      setState(() {
        _results = [];
        _searching = false;
        _searchError = 'Could not search posts.';
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _onQueryChanged('');
  }

  Widget _buildSearchResults() {
    if (_searching) {
      return const Text('Searching...');
    }
    if (_searchError != null) {
      return Text(_searchError!);
    }
    if (_results.isEmpty) {
      return Text('No posts found for "$_query".');
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _results.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, i) => PostListTile(post: _results[i]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            labelText: 'Search posts',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear search',
                  ),
          ),
          textInputAction: TextInputAction.search,
          onChanged: _onQueryChanged,
          onSubmitted: _onSubmitted,
        ),
        const SizedBox(height: 16),
        if (_query.isEmpty) const Feed() else _buildSearchResults(),
      ],
    );
  }
}
