import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database.dart';
import '../models.dart';

class SaleScreen extends StatefulWidget {
  const SaleScreen({super.key});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  List<Product> _products = [];
  Product? _selected;
  final _qty = TextEditingController(text: '1');
  final _discount = TextEditingController(text: '0');
  bool _loading = true;
  String _today = '';

  @override
  void initState() {
    super.initState();
    _today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await DatabaseHelper.instance.getProducts();
    setState(() {
      _products = list;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _qty.dispose();
    _discount.dispose();
    super.dispose();
  }

  Future<void> _saveSale() async {
    if (_selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ابتدا یک کالا انتخاب کنید')),
      );
      return;
    }
    final qty = int.tryParse(_qty.text) ?? 0;
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعداد معتبر وارد کنید')),
      );
      return;
    }
    if (qty > _selected!.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('موجودی کافی نیست (${_selected!.stock})')),
      );
      return;
    }
    final discount = double.tryParse(_discount.text) ?? 0;
    final total = (_selected!.salePrice * qty) - discount;

    final sale = Sale(
      productId: _selected!.id!,
      productName: _selected!.name,
      quantity: qty,
      unitPrice: _selected!.salePrice,
      purchasePrice: _selected!.purchasePrice,
      discount: discount,
      total: total,
      date: _today,
    );
    await DatabaseHelper.instance.insertSale(sale);

    final updated = Product(
      id: _selected!.id,
      name: _selected!.name,
      category: _selected!.category,
      color: _selected!.color,
      size: _selected!.size,
      purchasePrice: _selected!.purchasePrice,
      salePrice: _selected!.salePrice,
      stock: _selected!.stock - qty,
    );
    await DatabaseHelper.instance.updateProduct(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فروش ثبت شد: ${total.toStringAsFixed(0)} تومان')),
      );
      setState(() {
        _selected = null;
        _qty.text = '1';
        _discount.text = '0';
      });
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ثبت فروش')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? const Center(child: Text('ابتدا کالا ثبت کنید'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DropdownButtonFormField<Product>(
                      value: _selected,
                      decoration: const InputDecoration(
                        labelText: 'انتخاب کالا',
                        border: OutlineInputBorder(),
                      ),
                      items: _products
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(
                                  '${p.name} (${p.color}/${p.size}) - موجودی ${p.stock}',
                                ),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selected = v),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _qty,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'تعداد',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _discount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'تخفیف (تومان)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveSale,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('ثبت فروش',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
    );
  }
}
