import 'package:flutter/material.dart';
import 'package:picorigin/service/image_search.dart';
import 'package:picorigin/widget.dart';

Future<void> showSearchEngines(BuildContext context, String url) async {
  final List<List<String>> results;
  try {
    results = await generateUrls(url);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('无法读取搜图引擎，请在关于页检查设置')));
    }
    return;
  }
  if (!context.mounted) return;
  if (results.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('未启用搜图引擎，请前往「关于 > 管理搜图引擎」开启')));
    return;
  }
  showLinkButtonsPopup(context, results);
}

class SearchEnginesPage extends StatefulWidget {
  const SearchEnginesPage({super.key});

  @override
  State<SearchEnginesPage> createState() => _SearchEnginesPageState();
}

class _SearchEnginesPageState extends State<SearchEnginesPage> {
  List<SearchEngine>? _engines;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _update();
  }

  Future<void> _update([List<SearchEngine>? next]) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (next != null) await SearchEngine.save(next);
      final engines = next ?? await SearchEngine.load();
      if (mounted) setState(() => _engines = engines);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next == null ? '读取失败' : '保存失败，请重试')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(String message, List<SearchEngine> next) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('确定')),
        ],
      ),
    );
    if (mounted && ok == true) await _update(next);
  }

  Future<void> _add() async {
    final form = GlobalKey<FormState>();
    var name = '';
    var template = '';
    final engine = await showDialog<SearchEngine>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('新增搜图引擎'),
        scrollable: true,
        content: Form(
          key: form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              autofocus: true,
              decoration: const InputDecoration(labelText: '引擎名称'),
              validator: (s) => s == null || s.trim().isEmpty ? '请输入名称' : null,
              onSaved: (s) => name = s!.trim(),
            ),
            TextFormField(
              autocorrect: false,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: '网址模板',
                hintText: 'https://example.com/?url={url}',
                helperText: '用 {url} 代表图片链接',
                errorMaxLines: 3,
              ),
              validator: (s) => SearchEngine.validTemplate(s?.trim() ?? '') ? null : '请输入含 {url} 的 HTTP 或 HTTPS 网址',
              onSaved: (s) => template = s!.trim(),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('取消')),
          FilledButton(onPressed: () {
            if (!form.currentState!.validate()) return;
            form.currentState!.save();
            Navigator.pop(dialog, SearchEngine(name, template));
          }, child: const Text('添加')),
        ],
      ),
    );
    if (mounted && engine != null) await _update([..._engines!, engine]);
  }

  @override
  Widget build(BuildContext context) {
    final engines = _engines;
    return Scaffold(
      appBar: AppBar(
        title: const Text('管理搜图引擎'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          TextButton.icon(onPressed: _busy || engines == null ? null : _add, icon: const Icon(Icons.add), label: const Text('新增引擎')),
          TextButton.icon(
            onPressed: _busy ? null : () => _confirm('恢复默认将移除自定义引擎并重新启用全部默认引擎。是否继续？', SearchEngine.defaults),
            icon: const Icon(Icons.restore), label: const Text('恢复默认'),
          ),
        ]),
        if (_busy) const LinearProgressIndicator(),
        Expanded(child: engines == null
            ? Center(child: _busy ? null : TextButton(onPressed: () => _update(), child: const Text('重新加载')))
            : engines.isEmpty
                ? const Center(child: Text('暂无引擎，请新增或恢复默认'))
                : ListView.builder(
                    itemCount: engines.length,
                    itemBuilder: (context, i) {
                      final engine = engines[i];
                      return ListTile(
                        leading: Switch(value: engine.enabled, onChanged: _busy ? null : (value) {
                          final next = [...engines];
                          next[i] = SearchEngine(engine.name, engine.template, enabled: value);
                          _update(next);
                        }),
                        title: Text(engine.name),
                        subtitle: Text(engine.template, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          tooltip: '删除 ${engine.name}',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: _busy ? null : () => _confirm('删除「${engine.name}」？', [...engines]..removeAt(i)),
                        ),
                      );
                    },
                  )),
      ])),
    );
  }
}
