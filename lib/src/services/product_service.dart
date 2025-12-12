import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /* ============================================================
      GET SEMUA PRODUK
  ============================================================ */
  Future<List<Map<String, dynamic>>> getProducts() async {
    final snapshot = await _db.collection('produk').get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return {
        'id': doc.id,
        'nama': data['nama'] ?? '',
        'harga': (data['harga'] ?? 0) as int,
        'stok': (data['stok'] ?? 0) as int,
        'kategori': data['kategori'] ?? '',
        'imageUrl': data['imageUrl'] ?? '',
      };
    }).toList();
  }

  /* ============================================================
      TAMBAH PRODUK (ADMIN)
  ============================================================ */
  Future<void> tambahProduk(
    String nama,
    int harga,
    int stok,
    String imageUrl, {
    String kategori = '',
  }) async {
    await _db.collection('produk').add({
      'nama': nama,
      'harga': harga,
      'stok': stok,
      'imageUrl': imageUrl,
      'kategori': kategori,
      'createdAt': Timestamp.now(),
    });
  }

  /* ============================================================
      UPDATE PRODUK (ADMIN)
  ============================================================ */
  Future<void> updateProduk({
    required String id,
    String? nama,
    int? harga,
    int? stok,
    String? imageUrl,
    String? kategori,
  }) async {
    final updateData = <String, dynamic>{};

    if (nama != null) updateData['nama'] = nama;
    if (harga != null) updateData['harga'] = harga;
    if (stok != null) updateData['stok'] = stok;
    if (imageUrl != null) updateData['imageUrl'] = imageUrl;
    if (kategori != null) updateData['kategori'] = kategori;

    await _db.collection('produk').doc(id).update(updateData);
  }

  /* ============================================================
      HAPUS PRODUK (ADMIN)
  ============================================================ */
  Future<void> hapusProduk(String id) async {
    await _db.collection('produk').doc(id).delete();
  }

  /* ============================================================
      CHECKOUT – Kurangi stok + simpan transaksi
  ============================================================ */
  Future<void> checkoutCart(List<Map<String, dynamic>> cartItems) async {
    if (cartItems.isEmpty) return;

    final batch = _db.batch();
    int totalBayar = 0;

    for (final item in cartItems) {
      final String id = item['id'];
      final int qty = item['qty'];
      final int harga = item['harga'];

      final docRef = _db.collection('produk').doc(id);
      final snapshot = await docRef.get();

      if (!snapshot.exists) {
        throw Exception("Produk dengan ID $id tidak ditemukan");
      }

      final data = snapshot.data()!;
      final int stokSekarang = data['stok'] ?? 0;

      if (stokSekarang < qty) {
        throw Exception("Stok produk '${item['nama']}' tidak cukup");
      }

      // Kurangi stok
      batch.update(docRef, {'stok': stokSekarang - qty});

      // Hitung total bayar
      totalBayar += qty * harga;
    }

    // Simpan transaksi
    final transaksiRef = _db.collection('transaksi').doc();
    batch.set(transaksiRef, {
      'items': cartItems,
      'total': totalBayar,
      'tanggal': Timestamp.now(),
      'status': 'berhasil',
    });

    await batch.commit();
  }

  /* ============================================================
      STREAM PRODUK – dipakai halaman Admin (EditProdukPage)
  ============================================================ */
  Stream<QuerySnapshot<Map<String, dynamic>>> streamProduk() {
    return _db.collection('produk').snapshots();
  }

  /* ============================================================
      GET PRODUK BY ID (untuk halaman edit spesifik)
  ============================================================ */
  Future<Map<String, dynamic>?> getProdukById(String id) async {
    final doc = await _db.collection('produk').doc(id).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return {
      'id': doc.id,
      ...data,
    };
  }
}
