import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ListPage extends StatefulWidget {
  final SharedPreferences prefs; final bool student;
  const ListPage({super.key, required this.prefs, required this.student});
  @override State<ListPage> createState() => _ListPageState();
}
class _ListPageState extends State<ListPage> {
  String get keyName => widget.student ? 'exams' : 'business';
  List<String> get items => widget.prefs.getStringList(keyName) ?? [];
  Future<void> add() async {
    final c = TextEditingController();
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: Text(widget.student ? 'Add exam details' : 'Add business record'), content: TextField(controller: c, maxLines: 3), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save'))]));
    c.dispose();
    if (value != null && value.isNotEmpty) { await widget.prefs.setStringList(keyName, [...items, value]); if (mounted) setState(() {}); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.student ? 'Exam Manager' : 'Business records')),
    body: items.isEmpty ? const Center(child: Text('No records yet. Tap + to add one.')) : ListView(children: [for (final item in items) ListTile(title: Text(item))]),
    floatingActionButton: FloatingActionButton(onPressed: add, child: const Icon(Icons.add)));
}
