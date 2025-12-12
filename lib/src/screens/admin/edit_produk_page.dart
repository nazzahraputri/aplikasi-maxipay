import 'package:flutter/material.dart';
import '../../services/product_service.dart';

class EditProdukPage extends StatefulWidget {
  const EditProdukPage({super.key});

  @override
  State<EditProdukPage> createState() => _EditProdukPageState();
}

class _EditProdukPageState extends State<EditProdukPage> {
  final _formKey = GlobalKey<FormState>();

  final _namaC = TextEditingController();
  final _hargaC = TextEditingController();
  final _stokC = TextEditingController();
  final _imageUrlC = TextEditingController();
  final _kategoriC = TextEditingController();

  final ProductService _productService = ProductService();

  Map<String, dynamic>? product;
  bool _initialized = false;
  bool loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        product = args;
        _namaC.text = product?['nama'] ?? '';
        _hargaC.text = (product?['harga'] ?? 0).toString();
        _stokC.text = (product?['stok'] ?? 0).toString();
        _imageUrlC.text = product?['imageUrl'] ?? '';
        _kategoriC.text = product?['kategori'] ?? '';
      }
      _initialized = true;
    }
  }

  Future<void> _simpan() async {
    if (product == null) return;
    if (!_formKey.currentState!.validate()) return;

    final id = product!['id'] as String;
    final nama = _namaC.text.trim();
    final harga = int.tryParse(_hargaC.text.trim()) ?? 0;
    final stok = int.tryParse(_stokC.text.trim()) ?? 0;
    final imageUrl = _imageUrlC.text.trim();
    final kategori = _kategoriC.text.trim();

    setState(() => loading = true);

    try {
      await _productService.updateProduk(
        id: id,
        nama: nama,
        harga: harga,
        stok: stok,
        imageUrl: imageUrl,
        kategori: kategori,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil diperbarui')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal update produk: $e')),
      );
    }

    setState(() => loading = false);
  }

  @override
  void dispose() {
    _namaC.dispose();
    _hargaC.dispose();
    _stokC.dispose();
    _imageUrlC.dispose();
    _kategoriC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (product == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Produk'),
          backgroundColor: const Color(0xFF6D4AFF),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('Data produk tidak tersedia')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        title: const Text('Edit Produk'),
        backgroundColor: const Color(0xFF6D4AFF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _namaC,
                    decoration: const InputDecoration(
                      labelText: 'Nama Produk',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _hargaC,
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Harga wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stokC,
                    decoration: const InputDecoration(
                      labelText: 'Stok',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Stok wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imageUrlC,
                    decoration: const InputDecoration(
                      labelText: 'Image URL',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _kategoriC,
                    decoration: const InputDecoration(
                      labelText: 'Kategori (opsional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : _simpan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6D4AFF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'Update Produk',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
