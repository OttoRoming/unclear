import 'package:cloud_firestore/cloud_firestore.dart';

class Settings {
  final bool darkMode;
  final bool highContrast;
  final bool largeText;

  const Settings({
    required this.darkMode,
    required this.highContrast,
    required this.largeText,
  });

  static const Settings defaults = Settings(
    darkMode: true,
    highContrast: false,
    largeText: false,
  );

  static Settings fromMap(Map<String, dynamic> data) {
    return Settings(
      darkMode: data['darkMode'] as bool? ?? defaults.darkMode,
      highContrast: data['highContrast'] as bool? ?? defaults.highContrast,
      largeText: data['largeText'] as bool? ?? defaults.largeText,
    );
  }

  Map<String, dynamic> toMap() => {
    'darkMode': darkMode,
    'highContrast': highContrast,
    'largeText': largeText,
  };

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

  Stream<Settings?> streamSettings(String uid) {
    return _settings
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? Settings.fromMap(doc.data()!) : null);
  }

  Future<void> saveSettings(String uid, Settings settings) {
    return _settings.doc(uid).set(settings.toMap());
  }
}
