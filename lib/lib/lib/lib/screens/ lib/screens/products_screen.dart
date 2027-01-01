import 'package:flutter/material.dart';
import '../database.dart';
import '../models.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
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

  Future<void> _openForm([Product? product]) async {
    final result = await Navigator.push<Product>(
      context,
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
    if (result != null) _load();
  }

  Future<void> _delete(Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف کالا'),
        content: Text('«${p.name}» حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('خیر'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('بله', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseHelper.instance.deleteProduct(p.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('کالاها')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? const Center(child: Text('هنوز کالایی ثبت نشده'))
              : ListView.builder(
                  itemCount: _products.length,
                  itemBuilder: (context, i) {
                    final p = _products[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(p.name),
                        subtitle: Text(
                          '${p.category} | ${p.color} | ${p.size}\n'
                          'خرید: ${p.purchasePrice.toStringAsFixed(0)} | '
                          'فروش: ${p.salePrice.toStringAsFixed(0)} | '
                          'موجودی: ${p.stock}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _openForm(p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _delete(p),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _color;
  late final TextEditingController _size;
  late final TextEditingController _purchase;
  late final TextEditingController _sale;
  late final TextEditingController _stock;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _category = TextEditingController(text: p?.category ?? '');
    _color = TextEditingController(text: p?.color ?? '');
    _size = TextEditingController(text: p?.size ?? '');
    _purchase = TextEditingController(
        text: p != null ? p.purchasePrice.toStringAsFixed(0) : '');
    _sale = TextEditingController(
        text: p != null ? p.salePrice.toStringAsFixed(0) : '');
    _stock = TextEditingController(text: p?.stock.toString() ?? '0');
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _color.dispose();
    _size.dispose();
    _purchase.dispose();
    _sale.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final product = Product(
      id: widget.product?.id,
      name: _name.text.trim(),
      category: _category.text.trim(),
      color: _color.text.trim(),
      size: _size.text.trim(),
      purchasePrice: double.tryParse(_purchase.text) ?? 0,
      salePrice: double.tryParse(_sale.text) ?? 0,
      stock: int.tryParse(_stock.text) ?? 0,
    );
    if (product.id == null) {
      await DatabaseHelper.instance.insertProduct(product);
    } else {
      await DatabaseHelper.instance.updateProduct(product);
    }
    if (mounted) Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'ویرایش کالا' : 'کالای جدید')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_name, 'نام کالا', required: true),
            _field(_category, 'دسته‌بندی (مانتو، شلوار...)', required: true),
            _field(_color, 'رنگ', required: true),
            _field(_size, 'سایز', required: true),
            _field(_purchase, 'قیمت خرید (تومان)',
                required: true, number: true),
            _field(_sale, 'قیمت فروش (تومان)', required: true, number: true),
            _field(_stock, 'موجودی', required: true, number: true, integer: true),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('ذخیره', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool number = false,
    bool integer = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: number
            ? (integer ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true))
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (v) {
          if (required && (v == null || v.trim().isEmpty)) {
            return 'این فیلد الزامی است';
          }
          if (number && v != null && v.isNotEmpty) {
            if (double.tryParse(v) == null) return 'عدد معتبر وارد کنید';
          }
          return null;
        },
      ),
    );
  }
}
