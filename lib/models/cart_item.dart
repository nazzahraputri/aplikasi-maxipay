class CartItem {
  final String id;
  final String nama;
  final int harga;
  int qty;
  final String imageUrl;

  CartItem({
    required this.id,
    required this.nama,
    required this.harga,
    required this.qty,
    required this.imageUrl,
  });

  int get total => harga * qty;
}
