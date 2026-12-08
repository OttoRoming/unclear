import 'package:cloud_firestore/cloud_firestore.dart';

class Settings {
  final bool darkMode;
  final bool highContrast;
  final bool largeText;

  Settings({
    required this.darkMode,
    required this.highContrast,
    required this.largeText,
  });

  // https://medium.com/@rk0936626/copywith-method-in-dart-flutter-14f7829af2b3
  Settings copyWith({bool? darkMode, bool? highContrast, bool? largeText}) {
    return Settings(
      darkMode: darkMode ?? this.darkMode,
      highContrast: highContrast ?? this.highContrast,
      largeText: largeText ?? this.largeText,
    );
  }
}

class SettingsService {
  SettingsService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _settings =>
      _firestore.collection('settings');

  Future<void> saveSettings(String uid, Settings settings) {
    return _settings.doc(uid).set({
      'darkMode': settings.darkMode,
      'highContrast': settings.highContrast,
      'largeText': settings.largeText,
    });
  }
}
