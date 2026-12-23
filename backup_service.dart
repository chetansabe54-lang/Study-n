import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackupService {
  static Future<void> copy(SharedPreferences prefs) async {
    final data = jsonEncode({'format': 1, 'name': prefs.getString('name') ?? '',
      'exams': prefs.getStringList('exams') ?? [], 'business': prefs.getStringList('business') ?? []});
    await Clipboard.setData(ClipboardData(text: data));
  }
  static Future<bool> restore(SharedPreferences prefs, String raw) async {
    try {
      final d = jsonDecode(raw);
      if (d is! Map || d['format'] != 1 || d['name'] is! String || d['exams'] is! List || d['business'] is! List) return false;
      final exams = List<String>.from(d['exams']);
      final business = List<String>.from(d['business']);
      final a = await prefs.setString('name', d['name']);
      final b = await prefs.setStringList('exams', exams);
      final c = await prefs.setStringList('business', business);
      return a && b && c;
    } catch (_) { return false; }
  }
}
