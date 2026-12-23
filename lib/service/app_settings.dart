import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const defaultWorkerUrl = 'https://image-6eu.pages.dev';
const workerUrlPreferenceKey = 'worker_url';
const browserHistoryPreferenceKey = 'browser_recent_history';
const _browserChannel = MethodChannel('picorigin/browser');

Future<String> loadWorkerUrl() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(workerUrlPreferenceKey) ?? defaultWorkerUrl;
}

Future<void> saveWorkerUrl(String value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(workerUrlPreferenceKey, value.trim());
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

Future<List<String>> loadBrowserHistory() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getStringList(browserHistoryPreferenceKey) ?? [];
}

Future<void> openUrlInBrowser(String url, String? packageName) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) return;

  if (packageName != null && packageName.isNotEmpty) {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(browserHistoryPreferenceKey) ?? [];
    await prefs.setStringList(browserHistoryPreferenceKey, [
      packageName,
      ...history.where((item) => item != packageName),
    ]);
    try {
      final opened = await _browserChannel.invokeMethod<bool>('openUrl', {
        'url': uri.toString(),
        'packageName': packageName,
      });
      if (opened == true) return;
    } on Exception {
      // Fall back to the system handler if the selected browser cannot open the URL.
    }
  }

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
