import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

const _feedUrl = String.fromEnvironment('APK_UPDATE_FEED_URL');
const _buildNumber = int.fromEnvironment('APK_BUILD_NUMBER');

final apkUpdateProvider = FutureProvider.autoDispose<Uri?>((ref) async {
  if (kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android ||
      _buildNumber <= 0) {
    return null;
  }
  final feed = Uri.tryParse(_feedUrl);
  if (feed == null || feed.scheme != 'https' || feed.host.isEmpty) return null;

  final client = http.Client();
  ref.onDispose(client.close);
  try {
    final response = await client.get(feed).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return null;
    final manifest = jsonDecode(response.body);
    if (manifest is! Map<String, dynamic>) return null;
    final version = manifest['versionCode'];
    final download = manifest['apkUrl'];
    if (version is! int || version <= _buildNumber || download is! String) {
      return null;
    }
    final apk = Uri.tryParse(download);
    if (apk == null ||
        apk.scheme != 'https' ||
        apk.host != feed.host ||
        !apk.path.endsWith('.apk')) {
      return null;
    }
    return apk;
  } on Exception {
    return null;
  }
});
