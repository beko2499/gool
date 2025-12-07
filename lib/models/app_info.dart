class AppInfo {
  final String packageName;
  final String appName;
  final String? icon;
  final bool isBlocked;

  AppInfo({
    required this.packageName,
    required this.appName,
    this.icon,
    this.isBlocked = false,
  });

  AppInfo copyWith({
    String? packageName,
    String? appName,
    String? icon,
    bool? isBlocked,
  }) {
    return AppInfo(
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      icon: icon ?? this.icon,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'appName': appName,
      'icon': icon,
      'isBlocked': isBlocked,
    };
  }

  factory AppInfo.fromJson(Map<String, dynamic> json) {
    return AppInfo(
      packageName: json['packageName'],
      appName: json['appName'],
      icon: json['icon'],
      isBlocked: json['isBlocked'] ?? false,
    );
  }
}

class DistractingApp {
  static const List<String> commonDistractions = [
    'com.instagram.android',
    'com.facebook.katana',
    'com.twitter.android',
    'com.snapchat.android',
    'com.zhiliaoapp.musically', // TikTok
    'com.google.android.youtube',
    'com.whatsapp',
    'com.facebook.orca', // Messenger
    'com.reddit.frontpage',
    'com.pinterest',
    'com.netflix.mediaclient',
  ];

  static const Map<String, String> arabicNames = {
    'com.instagram.android': 'إنستغرام',
    'com.facebook.katana': 'فيسبوك',
    'com.twitter.android': 'تويتر',
    'com.snapchat.android': 'سناب شات',
    'com.zhiliaoapp.musically': 'تيك توك',
    'com.google.android.youtube': 'يوتيوب',
    'com.whatsapp': 'واتساب',
    'com.facebook.orca': 'ماسنجر',
    'com.reddit.frontpage': 'ريديت',
    'com.pinterest': 'بينترست',
    'com.netflix.mediaclient': 'نتفليكس',
  };

  static String getArabicName(String packageName) {
    return arabicNames[packageName] ?? packageName;
  }
}
