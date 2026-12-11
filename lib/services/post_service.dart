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
        posts = snapshot.docs.map((doc) {
          final data = doc.data();
          final lat = data['lat'];
          final lon = data['lon'];
          final author = data['author'];

          return Post(
            id: doc.id,
            message: data['message'] ?? '',
            drink: data['drink'] ?? '',
            author: author is String ? author : '',
            location: lat is num && lon is num
                ? LatLng(lat.toDouble(), lon.toDouble())
                : null,
          );
        }).toList();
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
}
