import 'package:flutter/material.dart';
import 'products_screen.dart';
import 'sale_screen.dart';
import 'expenses_screen.dart';
import 'report_screen.dart';
import 'backup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مدیریت فروشگاه لباس'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _menuTile(
              context,
              icon: Icons.inventory_2,
              label: 'کالاها',
              color: Colors.indigo,
              screen: const ProductsScreen(),
            ),
            _menuTile(
              context,
              icon: Icons.point_of_sale,
              label: 'ثبت فروش',
              color: Colors.green,
              screen: const SaleScreen(),
            ),
            _menuTile(
              context,
              icon: Icons.receipt_long,
              label: 'هزینه‌ها',
              color: Colors.orange,
              screen: const ExpensesScreen(),
            ),
            _menuTile(
              context,
              icon: Icons.bar_chart,
              label: 'گزارش سود خالص',
              color: Colors.red,
              screen: const ReportScreen(),
            ),
            _menuTile(
              context,
              icon: Icons.backup,
              label: 'پشتیبان‌گیری',
              color: Colors.teal,
              screen: const BackupScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required Widget screen,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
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
