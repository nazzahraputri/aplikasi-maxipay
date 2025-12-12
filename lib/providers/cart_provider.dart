import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _cartItems = [];

  // ✅ Getter Cart
  List<Map<String, dynamic>> get cartItems => _cartItems;

  // ✅ JUMLAH PRODUK DI CART (INI YANG ERROR SEBELUMNYA)
  int get totalItem => _cartItems.length;

  // ✅ TOTAL PEMBAYARAN
  int get totalBayar {
    int total = 0;
    for (var item in _cartItems) {
      final int qty = item['qty'] as int;
      final int harga = item['harga'] as int;
      total += qty * harga;
    }
    return total;
  }

  // ✅ TAMBAH KE CART
  void addToCart(Map<String, dynamic> product) {
    final index = _cartItems.indexWhere((item) => item['id'] == product['id']);

    if (index >= 0) {
      _cartItems[index]['qty'] += 1;
    } else {
      _cartItems.add({
        ...product,
        'qty': 1,
      });
    }

    notifyListeners();
  }

  // ✅ HAPUS ITEM
  void removeFromCart(String id) {
    _cartItems.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }

  // ✅ KOSONGKAN CART
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}
