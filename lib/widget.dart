import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:picorigin/l10n/app_localizations.dart';
import 'package:picorigin/main.dart';
import 'package:picorigin/service/ad.dart';
import 'package:picorigin/service/app_settings.dart';
import 'package:picorigin/service/share_handler.dart';
import 'package:picorigin/views/about.dart';
import 'package:picorigin/views/offline.dart';
import 'package:picorigin/views/online.dart';

VoidCallback showSnackBarGlobal(String type, String text) {
  final messenger = scaffoldMessengerKey.currentState;
  if (messenger == null) return () {};

  final context = messenger.context;

  if (type == "load") {
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(hours: 1),
        content: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  } else if (type == "success") {
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        content: GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: text));
          },
          child: Row(
            children: [
              Icon(Icons.check_circle, size: 16, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 3),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      ),
    );
  } else {
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: text));
          },
          child: Row(
            children: [
              Icon(Icons.error, size: 16, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 8),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      ),
    );
  }

  return () {
    scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  };
}

// 弹窗函数
void showLinkButtonsPopup(BuildContext context, List<List<String>> links) {
  final theme = Theme.of(context);
  final AdManager adManager = AdManager.instance;

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.link_options,
          style: theme.textTheme.headlineSmall,
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.6,
            maxHeight: MediaQuery.of(context).size.height * 0.35,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: links.map((link) {
                      return ElevatedButton(
                        onPressed: () async {
                          await showBrowserPicker(context, link[1]);
                        },
                        child: Text(link[0]),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();

                      adManager.showAdThen(() {});
                    },
                    icon: const Icon(Icons.check),
                    label: Text(
                      AppLocalizations.of(context)!.dismiss,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showBrowserPicker(BuildContext context, String url) async {
  final browsers = await getInstalledBrowsers();
  final history = await loadBrowserHistory();
  final byPackage = {for (final browser in browsers) browser['packageName']!: browser};
  final orderedPackages = [
    ...history.where(byPackage.containsKey),
    ...browsers
        .map((browser) => browser['packageName']!)
        .where((packageName) => !history.contains(packageName)),
  ];

  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('选择浏览器'),
      content: SizedBox(
        width: MediaQuery.of(dialogContext).size.width * 0.82,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(dialogContext).size.height * 0.6),
          child: ListView(
            shrinkWrap: true,
            children: [
              ...orderedPackages.map((packageName) {
                final browser = byPackage[packageName]!;
                return ListTile(
                  title: Text('${browser['name']} ($packageName)'),
                  onTap: () async {
                    Navigator.pop(dialogContext);
                    await openUrlInBrowser(url, packageName);
                  },
                );
              }),
              ListTile(
                title: const Text('跟随系统默认'),
                onTap: () async {
                  Navigator.pop(dialogContext);
                  await openUrlInBrowser(url, null);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('手动输入包名'),
                onTap: () async {
                  final packageName = await showDialog<String>(
                    context: dialogContext,
                    builder: (inputContext) {
                      final controller = TextEditingController();
                      return AlertDialog(
                        title: const Text('手动输入包名'),
                        content: TextField(
                          controller: controller,
                          autofocus: true,
                          decoration: const InputDecoration(hintText: '例如 com.android.chrome'),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(inputContext), child: const Text('取消')),
                          TextButton(
                            onPressed: () => Navigator.pop(inputContext, controller.text.trim()),
                            child: const Text('打开'),
                          ),
                        ],
                      );
                    },
                  );
                  if (packageName != null && packageName.isNotEmpty && dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                    await openUrlInBrowser(url, packageName);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('复制链接'),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: url));
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  showSnackBarGlobal('success', '链接已复制');
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  BottomNavBarState createState() => BottomNavBarState();
}

class BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[InternetPage(), IntranetPage(), AboutPage()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    // 初始化分享内容的接收
    ShareHandlerService().initPlatformState(context);
  }

  @override
  Widget build(BuildContext context) {
    // 获取当前主题
    final theme = Theme.of(context);

    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: const Icon(Icons.cloud), label: AppLocalizations.of(context)!.online),
          BottomNavigationBarItem(icon: const Icon(Icons.cloud_off), label: AppLocalizations.of(context)!.offline),
          BottomNavigationBarItem(icon: const Icon(Icons.perm_identity), label: AppLocalizations.of(context)!.about),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: theme.colorScheme.secondary,
        // 使用主题中的颜色
        unselectedItemColor: theme.colorScheme.onSurface,
        // 使用主题中的未选中颜色
        backgroundColor: theme.colorScheme.surface,
        // 使用主题中的背景颜色
        onTap: _onItemTapped,
      ),
    );
  }
}

void showTextPopup(BuildContext context, String initialText) {
  final theme = Theme.of(context);
  final List<String> tokens =
      initialText
          .replaceAll('\n', ' \n ') // 保留换行符作为单独的 token
          .split(RegExp(r'\s+')) // 按空格和换行拆分
          .where((element) => element.isNotEmpty)
          .toList();

  final Set<int> selectedIndices = {};

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) {
          bool isSelecting = false;

          return AlertDialog(
            title: Text(AppLocalizations.of(context)!.detail_info, style: theme.textTheme.headlineSmall),
            content: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.6,
                maxHeight: MediaQuery.of(context).size.height * 0.35,
              ),
              child: GestureDetector(
                onPanStart: (_) => isSelecting = true,
                onPanEnd: (_) => isSelecting = false,
                onPanCancel: () => isSelecting = false,
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: List.generate(tokens.length, (index) {
                      String token = tokens[index];
                      if (token == '\n') {
                        return SizedBox(width: double.infinity); // 换行
                      }

                      bool isSelected = selectedIndices.contains(index);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedIndices.remove(index);
                            } else {
                              selectedIndices.add(index);
                            }
                          });
                        },
                        onPanUpdate: (details) {
                          RenderBox renderBox = context.findRenderObject() as RenderBox;
                          Offset localPosition = renderBox.globalToLocal(details.globalPosition);

                          for (int i = 0; i < tokens.length; i++) {
                            final key = GlobalObjectKey(i);
                            final box = key.currentContext?.findRenderObject() as RenderBox?;
                            if (box != null) {
                              final offset = box.localToGlobal(Offset.zero);
                              final size = box.size;
                              final rect = offset & size;
                              if (rect.contains(details.globalPosition)) {
                                setState(() {
                                  selectedIndices.add(i);
                                });
                                break;
                              }
                            }
                          }
                        },
                        child: Container(
                          key: GlobalObjectKey(index),
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            token,
                            style: TextStyle(
                              color:
                                  isSelected
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
            actions: [
              ElevatedButton.icon(
                onPressed: () {
                  final selectedText = selectedIndices
                      .map((i) => tokens[i])
                      .join(' ')
                      .replaceAll(' \n ', '\n'); // 恢复换行
                  Clipboard.setData(ClipboardData(text: selectedText));
                  showSnackBarGlobal('success', AppLocalizations.of(context)!.selected_copied);
                },
                icon: Icon(Icons.copy),
                label: Text(AppLocalizations.of(context)!.copy),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: Icon(Icons.check),
                label: Text(AppLocalizations.of(context)!.conform),
              ),
            ],
          );
        },
      );
    },
  );
}
