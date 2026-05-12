import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import 'daftar_tugas_screen.dart';
import 'pengaturan_screen.dart';
import 'tambah_tugas_screen.dart';

/// Halaman beranda: ringkasan statistik + navigasi menu.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _totalSelesai = 0;
  int _totalBelum = 0;
  Map<String, int> _selesaiPerHari = {};
  bool _loading = true;

  String _displayName = 'User';

  // Format tanggal Indonesia di UI.
  final DateFormat _indoDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID');

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  /// Ambil data statistik terbaru dari DB.
  /// Dipanggil saat initState dan saat kembali dari halaman lain.
  Future<void> _refreshData() async {
    setState(() => _loading = true);

    final db = DatabaseHelper.instance;
    final selesai = await db.getTotalSelesai();
    final belum = await db.getTotalBelumSelesai();
    final perHari = await db.getSelesaiPerHari();
    final displayName = await db.getSetting('display_name');

    if (!mounted) return;
    setState(() {
      _totalSelesai = selesai;
      _totalBelum = belum;
      _selesaiPerHari = perHari;
      _displayName = (displayName == null || displayName.trim().isEmpty)
          ? 'User'
          : displayName.trim();
      _loading = false;
    });
  }

  /// Navigasi ke halaman lain, lalu refresh lagi saat pop.
  Future<void> _go(Widget page) async {
    final result =
        await Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    // Refresh hanya jika halaman mengembalikan sinyal perubahan.
    // Default: jika null, kita tetap refresh agar aman.
    if (result == null || result == true) {
      await _refreshData();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Palet dominan merah untuk beranda.
    const primaryRed = Color(0xFFC62828);
    const headerRed2 = Color(0xFFE53935);

    final todayText = _indoDate.format(DateTime.now());
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Beranda'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _refreshData,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Header/hero section.
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 78, 16, 18),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [primaryRed, headerRed2],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, $_displayName',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            todayText,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.92),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),

                    // Body content in white card-like area.
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(22),
                          topRight: Radius.circular(22),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Card statistik (lebih "premium").
                            Row(
                              children: [
                                Expanded(
                                  child: _statCard(
                                    title: 'TUGAS SELESAI',
                                    value: _totalSelesai.toString(),
                                    valueColor: Colors.green.shade700,
                                    accent: Colors.green.shade50,
                                    icon: Icons.check_circle_rounded,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _statCard(
                                    title: 'BELUM SELESAI',
                                    value: _totalBelum.toString(),
                                    valueColor: primaryRed,
                                    accent: const Color(0xFFFFEBEE),
                                    icon: Icons.schedule_rounded,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Section grafik.
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Produktivitas (7 hari)',
                                  style: TextStyle(fontWeight: FontWeight.w900),
                                ),
                                Text(
                                  'Selesai/hari',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(color: Colors.grey.shade200),
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 12, 12, 8),
                                child: SizedBox(
                                  height: 220,
                                  child: _barChart7Hari(),
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              'Menu Utama',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),

                            // Menu utama.
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: 4,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 112,
                              ),
                              itemBuilder: (context, index) {
                                switch (index) {
                                  case 0:
                                    return _menuCard(
                                      title: 'Tambah Tugas Penting',
                                      subtitle: 'Prioritas tinggi',
                                      icon: Icons.add_circle,
                                      color: Colors.red.shade700,
                                      onTap: () => _go(
                                        const TambahTugasScreen(
                                          kategori: 'penting',
                                        ),
                                      ),
                                    );
                                  case 1:
                                    return _menuCard(
                                      title: 'Tambah Tugas Biasa',
                                      subtitle: 'Aktivitas harian',
                                      icon: Icons.add_circle,
                                      color: Colors.green.shade700,
                                      onTap: () => _go(
                                        const TambahTugasScreen(kategori: 'biasa'),
                                      ),
                                    );
                                  case 2:
                                    return _menuCard(
                                      title: 'Daftar Tugas',
                                      subtitle: 'Lihat semua',
                                      icon: Icons.list_alt,
                                      color: Colors.blue.shade700,
                                      onTap: () => _go(const DaftarTugasScreen()),
                                    );
                                  default:
                                    return _menuCard(
                                      title: 'Pengaturan',
                                      subtitle: 'Nama & password',
                                      icon: Icons.settings,
                                      color: Colors.grey.shade700,
                                      onTap: () => _go(const PengaturanScreen()),
                                    );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _pill({
    required IconData icon,
    required String label,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: foreground, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  /// Widget card statistik ringkas.
  Widget _statCard({
    required String title,
    required String value,
    required Color valueColor,
    required Color accent,
    required IconData icon,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [accent, Colors.white],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Icon(icon, color: valueColor, size: 20),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.8,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tombol menu berbentuk card.
  Widget _menuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 11,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Membuat bar chart berdasarkan 7 hari terakhir.
  ///
  /// Data sumber: `_selesaiPerHari` (key: yyyy-MM-dd).
  Widget _barChart7Hari() {
    // Palet dominan merah untuk chart.
    const primaryRed = Color(0xFFC62828);

    final now = DateTime.now();

    // Buat list tanggal dari 6 hari lalu sampai hari ini.
    final days = List.generate(7, (i) {
      final d = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i));
      return d;
    });

    final dfKey = DateFormat('yyyy-MM-dd');

    // Ambil nilai per hari dan tentukan maxY untuk skala grafik.
    double maxY = 0;
    final values = <int>[];
    for (final d in days) {
      final k = dfKey.format(d);
      final v = _selesaiPerHari[k] ?? 0;
      values.add(v);
      if (v > maxY) maxY = v.toDouble();
    }

    maxY = maxY < 3 ? 3 : maxY + 1;

    // Label X (hari) urut 7 hari.
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        baselineY: 0,
        barTouchData: BarTouchData(
          enabled: false,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (_, __, ___, ____) => null,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: 1,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  value.toInt().toString(),
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i > 6) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) => FlLine(
            color: value == 0 ? Colors.grey.shade300 : Colors.grey.shade200,
            strokeWidth: value == 0 ? 1.4 : 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(7, (i) {
          final v = values[i].toDouble();
          return BarChartGroupData(
            x: i,
            barsSpace: 4,
            showingTooltipIndicators: const [],
            barRods: [
              BarChartRodData(
                toY: v,
                color: primaryRed,
                width: 18,
                // Dibuat lebih "batang" (tidak terlalu rounded).
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxY,
                  color: Colors.grey.shade100,
                ),
              ),
            ],
          );
        }),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 0,
              color: Colors.grey.shade300,
              strokeWidth: 1.2,
            ),
          ],
        ),
      ),
    );
  }
}
