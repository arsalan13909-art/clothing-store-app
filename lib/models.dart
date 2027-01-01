class Product {
  int? id;
  String name;
  String category;
  String color;
  String size;
  double purchasePrice;
  double salePrice;
  int stock;

  Product({
    this.id,
    required this.name,
    required this.category,
    required this.color,
    required this.size,
    required this.purchasePrice,
    required this.salePrice,
    required this.stock,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'color': color,
      'size': size,
      'purchase_price': purchasePrice,
      'sale_price': salePrice,
      'stock': stock,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      color: map['color'],
      size: map['size'],
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      salePrice: (map['sale_price'] as num).toDouble(),
      stock: map['stock'],
    );
  }
}

class Sale {
  int? id;
  int productId;
  String productName;
  int quantity;
  double unitPrice;
  double purchasePrice;
  double discount;
  double total;
  String date; // YYYY-MM-DD

  Sale({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.purchasePrice,
    required this.discount,
    required this.total,
    required this.date,
  });

  double get grossProfit =>
      (unitPrice * quantity) - (purchasePrice * quantity) - discount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'purchase_price': purchasePrice,
      'discount': discount,
      'total': total,
      'date': date,
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'],
      productId: map['product_id'],
      productName: map['product_name'],
      quantity: map['quantity'],
      unitPrice: (map['unit_price'] as num).toDouble(),
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      discount: (map['discount'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      date: map['date'],
    );
  }
}

class Expense {
  int? id;
  String title;
  String category;
  double amount;
  String date; // YYYY-MM-DD

  Expense({
    this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'amount': amount,
      'date': date,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      title: map['title'],
      category: map['category'],
      amount: (map['amount'] as num).toDouble(),
      date: map['date'],
    );
  }
}
