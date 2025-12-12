import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../auth/auth_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  double todayRevenue = 0;
  String bestProduct = '-';
  List<FlSpot> grafikData = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final firestore = FirebaseFirestore.instance;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final sevenDaysAgo = todayStart.subtract(const Duration(days: 6));

    final snap = await firestore
        .collection('transaksi')
        .where('tanggal',
            isGreaterThanOrEqualTo: Timestamp.fromDate(sevenDaysAgo))
        .get();

    final Map<String, double> revenuePerDay = {};
    final Map<String, int> productCount = {};

    double today = 0;

    for (var doc in snap.docs) {
      final data = doc.data();

      final ts = data['tanggal'] as Timestamp?;
      final total = (data['total'] as num?)?.toDouble() ?? 0;
      final nama = data['nama'] as String? ?? '';

      if (ts == null) continue;
      final d = ts.toDate();

      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

      // Pendapatan per hari
      revenuePerDay[key] = (revenuePerDay[key] ?? 0) + total;

      // Hitung produk terlaris (berdasarkan jumlah transaksi)
      productCount[nama] = (productCount[nama] ?? 0) + 1;

      // Pendapatan hari ini
      if (d.year == now.year && d.month == now.month && d.day == now.day) {
        today += total;
      }
    }

    // Produk terlaris (fallback walaupun tahun beda)
    String best = '-';
    if (productCount.isNotEmpty) {
      best = productCount.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
    }

    // Data grafik 7 hari (D-6 ... H)
    final List<FlSpot> spots = [];
    for (int i = 0; i < 7; i++) {
      final day = sevenDaysAgo.add(Duration(days: i));
      final key =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

      final val = revenuePerDay[key] ?? 0;
      spots.add(FlSpot(i.toDouble(), val));
    }

    setState(() {
      todayRevenue = today;
      bestProduct = best;
      grafikData = spots;
    });
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: const Color(0xFF6D4AFF),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSummaryCards(),
                  const SizedBox(height: 16),
                  _buildGrafikCard(),
                  const SizedBox(height: 16),
                  _buildMenuCards(),
                  const SizedBox(height: 16),
                  _buildLogoutButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= SUMMARY CARDS =================

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _smallInfoCard(
            icon: Icons.payments_rounded,
            title: 'Pendapatan Hari Ini',
            value: 'Rp ${todayRevenue.toStringAsFixed(0)}',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _smallInfoCard(
            icon: Icons.star_rounded,
            title: 'Produk Terlaris',
            value: bestProduct,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _smallInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= GRAFIK =================

  Widget _buildGrafikCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Grafik Pendapatan 7 Hari Terakhir',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  borderData: FlBorderData(show: true),
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          int i = value.toInt();
                          if (i == 6) return const Text("H");
                          return Text("D-${6 - i}");
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots:
                          grafikData.isEmpty ? [const FlSpot(0, 0)] : grafikData,
                      isCurved: true,
                      color: Colors.purple,
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.purple.withOpacity(0.2),
                      ),
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= MENU NAVIGASI =================

  Widget _buildMenuCards() {
    return Column(
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6D4AFF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.list_alt, color: Color(0xFF6D4AFF)),
            ),
            title: const Text('Kelola Produk'),
            subtitle: const Text('Lihat & edit semua produk'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pushNamed(context, '/admin/kelola');
            },
          ),
        ),
        const SizedBox(height: 8),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.add_box, color: Colors.green),
            ),
            title: const Text('Tambah Produk'),
            subtitle: const Text('Tambahkan produk baru ke katalog'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pushNamed(context, '/admin/tambah');
            },
          ),
        ),
      ],
    );
  }

  // ================= LOGOUT =================

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _logout,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade100,
          foregroundColor: Colors.red.shade800,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
