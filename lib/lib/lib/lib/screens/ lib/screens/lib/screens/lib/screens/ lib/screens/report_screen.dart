import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String _mode = 'روزانه';
  DateTime _from = DateTime.now();
  DateTime _to = DateTime.now();
  bool _loading = true;
  double _totalSales = 0;
  double _grossProfit = 0;
  double _totalExpenses = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  Future<void> _load() async {
    setState(() => _loading = true);
    final from = _fmt(_from);
    final to = _fmt(_to);
    final s = await DatabaseHelper.instance.getTotalSales(from, to);
    final g = await DatabaseHelper.instance.getTotalGrossProfit(from, to);
    final e = await DatabaseHelper.instance.getTotalExpenses(from, to);
    setState(() {
      _totalSales = s;
      _grossProfit = g;
      _totalExpenses = e;
      _loading = false;
    });
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _from : _to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _from = picked;
          if (_to.isBefore(_from)) _to = _from;
        } else {
          _to = picked;
          if (_from.isAfter(_to)) _from = _to;
        }
      });
      _load();
    }
  }

  void _setMode(String mode) {
    final now = DateTime.now();
    setState(() {
      _mode = mode;
      if (mode == 'روزانه') {
        _from = now;
        _to = now;
      } else {
        _from = DateTime(now.year, now.month, 1);
        _to = now;
      }
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final netProfit = _grossProfit - _totalExpenses;
    return Scaffold(
      appBar: AppBar(title: const Text('گزارش سود خالص')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'روزانه', label: Text('روزانه')),
              ButtonSegment(value: 'ماهانه', label: Text('ماهانه')),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => _setMode(s.first),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(true),
                  icon: const Icon(Icons.calendar_today),
                  label: Text('از: ${_fmt(_from)}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(false),
                  icon: const Icon(Icons.calendar_today),
                  label: Text('تا: ${_fmt(_to)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ))
          else ...[
            _card('مجموع فروش', _totalSales, Colors.blue),
            _card('سود ناخالص', _grossProfit, Colors.green),
            _card('مجموع هزینه‌ها', _totalExpenses, Colors.orange),
            _card(
              'سود خالص',
              netProfit,
              netProfit >= 0 ? Colors.teal : Colors.red,
              bold: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _card(String title, double value, Color color, {bool bold = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            Text(
              '${value.toStringAsFixed(0)} تومان',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
