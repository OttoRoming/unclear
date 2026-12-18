import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class Post {
  final String id;
  final String message;
  final String drink;
  final String author;
  final String authorName;
  final LatLng? location;
  final bool likedByMe;
  final int likeCount;

  Post({
    required this.id,
    required this.message,
    required this.drink,
    required this.author,
    this.authorName = '',
    this.location,
    this.likedByMe = false,
    this.likeCount = 0,
  });
}

class PostService {
  PostService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  CollectionReference<Map<String, dynamic>> get _likes =>
      _firestore.collection('likes');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> createPost({
    required String uid,
    required String message,
    required String drink,
    LatLng? location,
  }) {
    final data = <String, dynamic>{
      'message': message.trim(),
      'drink': drink.trim(),
      'author': uid,
    };

    if (location != null) {
      data['lat'] = location.latitude;
      data['lon'] = location.longitude;
    }

    return _posts.add(data);
  }

  Future<void> setLiked({
    required String uid,
    required String postId,
    required bool liked,
  }) {
    final ref = _likes.doc('${uid}_$postId');
    return liked ? ref.set({'byUser': uid, 'post': postId}) : ref.delete();
  }

  Post _postFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String authorName = '',
    bool likedByMe = false,
    int likeCount = 0,
  }) {
    final data = doc.data() ?? const <String, dynamic>{};
    final lat = data['lat'];
    final lon = data['lon'];
    final author = data['author'];

    return Post(
      id: doc.id,
      message: data['message'] ?? '',
      drink: data['drink'] ?? '',
      author: author is String ? author : '',
      authorName: authorName,
      location: lat is num && lon is num
          ? LatLng(lat.toDouble(), lon.toDouble())
          : null,
      likedByMe: likedByMe,
      likeCount: likeCount,
    );
  }

  Stream<List<Post>> streamPosts(String uid) {
    // Combine posts, likes, and usernames into the feed data.
    return Stream.multi((controller) {
      List<Post>? posts;
      Map<String, String> authorNames = {};
      Map<String, int> likeCounts = {};
      Set<String> likedByMe = {};

      void emit() {
        final currentPosts = posts;
        if (currentPosts == null) {
          return;
        }

        controller.add([
          for (final post in currentPosts)
            Post(
              id: post.id,
              message: post.message,
              drink: post.drink,
              author: post.author,
              authorName: authorNames[post.author] ?? 'Unknown',
              location: post.location,
              likedByMe: likedByMe.contains(post.id),
              likeCount: likeCounts[post.id] ?? 0,
            ),
        ]);
      }

      final usersSub = _users.snapshots().listen((snapshot) {
        authorNames = {
          for (final doc in snapshot.docs)
            if (doc.data()['username'] is String)
              doc.id: doc.data()['username'] as String,
        };
        emit();
      }, onError: controller.addError);

      final postsSub = _posts.snapshots().listen((snapshot) {
        posts = snapshot.docs.map((doc) => _postFromDoc(doc)).toList();
        emit();
      }, onError: controller.addError);

      final likesSub = _likes.snapshots().listen((snapshot) {
        final Map<String, int> counts = {};
        final Set<String> liked = {};

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final postId = data['post'];
          if (postId is! String) {
            continue;
          }

          counts[postId] = (counts[postId] ?? 0) + 1;
          if (data['byUser'] == uid) {
            liked.add(postId);
          }
        }

        likeCounts = counts;
        likedByMe = liked;
        emit();
      }, onError: controller.addError);

      controller.onCancel = () async {
        await usersSub.cancel();
        await postsSub.cancel();
        await likesSub.cancel();
      };
    });
  }

  Stream<Post?> streamPost({required String uid, required String postId}) {
    return Stream.multi((controller) {
      DocumentSnapshot<Map<String, dynamic>>? postDoc;
      String? authorName;
      int likeCount = 0;
      bool likedByMe = false;
      StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? userSub;

      void emit() {
        final doc = postDoc;
        if (doc == null) {
          return;
        }
        if (!doc.exists) {
          controller.add(null);
          return;
        }

        controller.add(
          _postFromDoc(
            doc,
            authorName: authorName ?? 'Unknown',
            likedByMe: likedByMe,
            likeCount: likeCount,
          ),
        );
      }

      final postSub = _posts.doc(postId).snapshots().listen((doc) {
        postDoc = doc;
        userSub?.cancel();
        userSub = null;
        authorName = null;

        if (doc.exists) {
          final author = doc.data()?['author'];
          if (author is String) {
            userSub = _users.doc(author).snapshots().listen((user) {
              final username = user.data()?['username'];
              authorName = username is String ? username : null;
              emit();
            }, onError: controller.addError);
          }
        }

        emit();
      }, onError: controller.addError);

      final likesSub = _likes
          .where('post', isEqualTo: postId)
          .snapshots()
          .listen((snapshot) {
            var count = 0;
            var liked = false;

            for (final doc in snapshot.docs) {
              final data = doc.data();
              count++;
              if (data['byUser'] == uid) {
                liked = true;
              }
            }

            likeCount = count;
            likedByMe = liked;
            emit();
          }, onError: controller.addError);

      controller.onCancel = () async {
        await userSub?.cancel();
        await postSub.cancel();
        await likesSub.cancel();
      };
    });
  }
}
