import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import '../services/backup_service.dart';
import 'records.dart';

class Home extends StatefulWidget {
  final SharedPreferences prefs;
  const Home({super.key, required this.prefs});
  @override State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  String? dashboard;
  String get name => widget.prefs.getString('name') ?? '';
  List<String> get exams => widget.prefs.getStringList('exams') ?? [];
  List<String> get business => widget.prefs.getStringList('business') ?? [];
  Future<void> edit(String title, String initial, Future<bool> Function(String) save) async {
    final c = TextEditingController(text: initial);
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(title), content: TextField(controller: c, autofocus: true, maxLines: 3),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save'))]));
    c.dispose();
    if (value != null && value.isNotEmpty) {
      final ok = await save(value);
      if (mounted) { setState(() {}); if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Save failed'))); }
    }
  }
  void openList(bool student) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ListPage(prefs: widget.prefs, student: student)));
  }
  Future<void> backup() async {
    await BackupService.copy(widget.prefs);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup copied. Save it somewhere private.')));
  }
  Future<void> restore() async {
    final c = TextEditingController();
    final raw = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Restore backup'), content: TextField(controller: c, maxLines: 5, decoration: const InputDecoration(hintText: 'Paste backup JSON')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Replace data'))]));
    c.dispose();
    if (raw == null) return;
    final ok = await BackupService.restore(widget.prefs, raw);
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Backup restored' : 'Invalid backup or restore failed')));
    }
  }
  Widget tile(IconData icon, String label, VoidCallback action) => Card(child: ListTile(leading: Icon(icon, color: navy), title: Text(label), trailing: const Icon(Icons.chevron_right), onTap: action));
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(dashboard == null ? 'StudyNest' : '$dashboard Dashboard'), actions: [
      if (dashboard != null) IconButton(tooltip: 'Switch dashboard', icon: const Icon(Icons.swap_horiz), onPressed: () => setState(() => dashboard = null))]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Icon(Icons.school, size: 64, color: navy),
      const SizedBox(height: 12),
      Text(dashboard == null ? 'Welcome to StudyNest' : 'Welcome${name.isEmpty ? '' : ', $name'}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 20),
      if (dashboard == null) ...[
        tile(Icons.school_outlined, 'Student Dashboard', () => setState(() => dashboard = 'Student')),
        tile(Icons.business_center_outlined, 'Business Dashboard', () => setState(() => dashboard = 'Business')),
      ] else if (dashboard == 'Student') ...[
        tile(Icons.event_note, 'Exam Manager', () => openList(true)),
      ] else ...[
        tile(Icons.inventory_2_outlined, 'Business records', () => openList(false)),
      ],
      tile(Icons.person_outline, 'Profile', () => edit('Your name', name, (v) => widget.prefs.setString('name', v))),
      tile(Icons.backup_outlined, 'Copy manual backup', backup),
      tile(Icons.restore, 'Restore backup', restore),
      if (dashboard != null) tile(Icons.swap_horiz, 'Switch Dashboard', () => setState(() => dashboard = null)),
    ]));
}
