import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  String metodePembayaran = "cash";

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final total = cart.totalBayar;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F0FA),
      appBar: AppBar(
        title: const Text("Metode Pembayaran"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // =============================
            // PILIHAN METODE BAYAR
            // =============================
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [

                  RadioListTile<String>(
                    value: "cash",
                    groupValue: metodePembayaran,
                    onChanged: (value) {
                      setState(() {
                        metodePembayaran = value!;
                      });
                    },
                    title: const Text("Bayar Tunai (Cash)"),
                    subtitle: const Text("Bayar langsung di kasir"),
                  ),

                  const Divider(),

                  RadioListTile<String>(
                    value: "dana",
                    groupValue: metodePembayaran,
                    onChanged: (value) {
                      setState(() {
                        metodePembayaran = value!;
                      });
                    },
                    title: const Text("E-Wallet DANA"),
                    subtitle: const Text("Pembayaran via aplikasi DANA"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // =============================
            // TOTAL BAYAR
            // =============================
            Text(
              "Total yang harus dibayar:",
              style: TextStyle(color: Colors.grey[700]),
            ),

            const SizedBox(height: 6),

            Text(
              "Rp $total",
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const Spacer(),

            // =============================
            // TOMBOL BAYAR (FIX TAMPIL & BISA DIKLIK)
            // =============================
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  cart.clearCart();
                  Navigator.pushReplacementNamed(context, '/success');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  "Bayar Sekarang",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
