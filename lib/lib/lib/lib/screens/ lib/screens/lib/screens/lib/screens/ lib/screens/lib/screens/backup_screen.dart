import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;
  String _status = 'آماده';

  Future<void> _backup() async {
    setState(() {
      _busy = true;
      _status = 'در حال پشتیبان‌گیری...';
    });
    try {
      final data = await DatabaseHelper.instance.getAllData();
      final jsonStr = jsonEncode(data);
      final dir = await getApplicationDocumentsDirectory();
      final stamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final file = File('${dir.path}/backup_$stamp.json');
      await file.writeAsString(jsonStr);
      setState(() {
        _status = 'پشتیبان ساخته شد:\n${file.path}';
        _busy = false;
      });
      await Share.shareXFiles([XFile(file.path)], text: 'پشتیبان فروشگاه لباس');
    } catch (e) {
      setState(() {
        _status = 'خطا: $e';
        _busy = false;
      });
    }
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _status = 'بازیابی نیاز به انتخاب فایل دارد...';
    });
    // نسخه اول: بازیابی دستی از مسیر مشخص
    setState(() {
      _status = 'برای بازیابی، فایل پشتیبان را در پوشه اسناد اپ قرار دهید و نام آن را وارد کنید (نسخه بعدی).';
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('پشتیبان‌گیری')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'پشتیبان‌گیری از کل داده‌ها (کالاها، فروش‌ها، هزینه‌ها) در یک فایل JSON. '
              'این فایل را می‌توانید در واتساپ، بلوتوث یا ایمیل ذخیره کنید.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _busy ? null : _backup,
              icon: const Icon(Icons.backup),
              label: const Text('ساخت پشتیبان و اشتراک‌گذاری'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _restore,
              icon: const Icon(Icons.restore),
              label: const Text('بازیابی (نسخه بعدی)'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 24),
            if (_busy) const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_status),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
