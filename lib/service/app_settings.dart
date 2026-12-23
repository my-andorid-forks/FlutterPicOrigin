import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const defaultWorkerUrl = 'https://image-6eu.pages.dev';
const workerUrlPreferenceKey = 'worker_url';
const browserPackagePreferenceKey = 'browser_package';
const _browserChannel = MethodChannel('picorigin/browser');

Future<String> loadWorkerUrl() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(workerUrlPreferenceKey) ?? defaultWorkerUrl;
}

Future<void> saveWorkerUrl(String value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(workerUrlPreferenceKey, value.trim());
}

Future<String?> loadBrowserPackage() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(browserPackagePreferenceKey);
}

Future<List<Map<String, String>>> getInstalledBrowsers() async {
  try {
    final result = await _browserChannel.invokeListMethod<dynamic>('getBrowsers');
    return (result ?? []).whereType<Map>().map((browser) => {
      'name': browser['name'].toString(),
      'packageName': browser['packageName'].toString(),
    }).toList();
  } on Exception {
    return [];
  }
}

Future<bool> openWebUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) return false;

  final packageName = await loadBrowserPackage();
  if (packageName != null && packageName.isNotEmpty) {
    try {
      final opened = await _browserChannel.invokeMethod<bool>('openUrl', {
        'url': uri.toString(),
        'packageName': packageName,
      });
      if (opened == true) return true;
    } on Exception {
      // Fall through to url_launcher when the selected browser is unavailable.
    }
  }

  if (await canLaunchUrl(uri)) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
  return false;
}
