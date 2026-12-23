import 'package:flutter/material.dart';
import 'package:picorigin/l10n/app_localizations.dart';
import 'package:picorigin/service/app_settings.dart';
import 'package:picorigin/widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String? _browserPackage;

  @override
  void initState() {
    super.initState();
    loadBrowserPackage().then((value) {
      if (mounted) setState(() => _browserPackage = value);
    });
  }

  Future<void> _chooseBrowser() async {
    final browsers = await getInstalledBrowsers();
    if (!mounted) return;
    final selected = await showDialog<String?>(
      context: context,
      builder: (context) => SimpleDialog(
          title: const Text('选择浏览器'),
          children: [
            SimpleDialogOption(onPressed: () => Navigator.pop(context, ''), child: const Text('跟随系统默认')),
            ...browsers.map((browser) => SimpleDialogOption(
              onPressed: () => Navigator.pop(context, browser['packageName']),
              child: Text('${browser['name']} (${browser['packageName']})'),
            )),
            SimpleDialogOption(
              onPressed: () async {
                final packageName = await showDialog<String>(
                  context: context,
                  builder: (context) {
                    final controller = TextEditingController();
                    return AlertDialog(
                      title: const Text('手动输入包名'),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: const InputDecoration(hintText: '例如 com.android.chrome'),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
                        TextButton(
                          onPressed: () => Navigator.pop(context, controller.text.trim()),
                          child: const Text('保存'),
                        ),
                      ],
                    );
                  },
                );
                if (packageName != null && packageName.isNotEmpty && context.mounted) {
                  Navigator.pop(context, packageName);
                }
              },
              child: const Text('手动输入包名'),
            ),
          ],
        ),
    );
    if (selected == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (selected.isEmpty) {
      await prefs.remove(browserPackagePreferenceKey);
    } else {
      await prefs.setString(browserPackagePreferenceKey, selected);
    }
    if (mounted) setState(() => _browserPackage = selected.isEmpty ? null : selected);
    showSnackBarGlobal('success', '浏览器设置已保存');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.about, style: Theme.of(context).textTheme.headlineMedium),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 头像
              CircleAvatar(radius: 60, backgroundImage: const AssetImage('assets/aaa.png')),
              const SizedBox(height: 20),

              Text('PicOrigin', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              // 开发者简介
              Text(
                AppLocalizations.of(context)!.from,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('选择浏览器'),
                subtitle: Text(_browserPackage == null ? '跟随系统默认' : _browserPackage!),
                trailing: const Icon(Icons.chevron_right),
                onTap: _chooseBrowser,
              ),
              ListTile(
                leading: const Icon(Icons.code),
                title: Text(AppLocalizations.of(context)!.source_code),
                subtitle: const Text('Github'),
                onTap: () async {
                  final opened = await openWebUrl('https://github.com/4evergr8/FlutterPicOrigin');
                  if (!opened) showSnackBarGlobal('error', '无法打开链接');
                },
              ),
              const SizedBox(height: 8), // 添加段落间距
              Column(
                crossAxisAlignment: CrossAxisAlignment.start, // 设置为左对齐
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center, // 确保圆点和文字对齐
                    children: [
                      Icon(Icons.circle_notifications, size: 15), // 更小的圆点
                      const SizedBox(width: 8), // 圆点和文字之间的间距
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.note1,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // 添加段落间距
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center, // 确保圆点和文字对齐
                    children: [
                      Icon(Icons.circle_notifications, size: 15), // 更小的圆点
                      const SizedBox(width: 8), // 圆点和文字之间的间距
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.note2,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // 添加段落间距
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center, // 确保圆点和文字对齐
                    children: [
                      Icon(Icons.circle_notifications, size: 15), // 更小的圆点
                      const SizedBox(width: 8), // 圆点和文字之间的间距
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.note3,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // 添加段落间距
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center, // 确保圆点和文字对齐
                    children: [
                      Icon(Icons.circle_notifications, size: 15), // 更小的圆点
                      const SizedBox(width: 8), // 圆点和文字之间的间距
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.note4,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // 添加段落间距
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center, // 确保圆点和文字对齐
                    children: [
                      Icon(Icons.circle_notifications, size: 15), // 更小的圆点
                      const SizedBox(width: 8), // 圆点和文字之间的间距
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.note5,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
