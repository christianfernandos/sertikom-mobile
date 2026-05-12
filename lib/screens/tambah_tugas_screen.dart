import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/todo_model.dart';

/// Halaman tambah tugas (dipakai untuk kategori penting & biasa).
//
/// Parameter `kategori` menentukan warna tombol/badge dan nilai yang disimpan.
class TambahTugasScreen extends StatefulWidget {
  final String kategori; // 'penting' atau 'biasa'
  const TambahTugasScreen({super.key, required this.kategori});

  @override
  State<TambahTugasScreen> createState() => _TambahTugasScreenState();
}

class _TambahTugasScreenState extends State<TambahTugasScreen> {
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();

  late DateTime _selectedDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Default tanggal = hari ini.
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  // Warna aksen berdasarkan kategori.
  Color get _accent => widget.kategori == 'penting'
      ? Colors.red.shade700
      : Colors.green.shade700;

  // Tombol simpan selalu merah agar konsisten dengan branding.
  Color get _saveButtonColor => Colors.red.shade700;

  // Judul appbar dinamis.
  String get _title => widget.kategori == 'penting'
      ? 'Tambah Tugas Penting'
      : 'Tambah Tugas Biasa';

  IconData get _categoryIcon =>
      widget.kategori == 'penting' ? Icons.priority_high_rounded : Icons.task_alt_rounded;

  String get _categorySubtitle => widget.kategori == 'penting'
      ? 'Untuk hal yang harus kamu selesaikan lebih dulu.'
      : 'Untuk aktivitas harian yang rutin dan santai.';

  /// Menampilkan date picker native.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  /// Validasi input lalu insert Todo ke SQLite.
  Future<void> _save() async {
    if (_saving) return;

    final judul = _judulController.text.trim();
    if (judul.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul tidak boleh kosong')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final todayIso = DateTime.now().toIso8601String();
      final due = DateFormat('yyyy-MM-dd').format(_selectedDate);

      final todo = Todo(
        judul: judul,
        deskripsi: _deskripsiController.text.trim().isEmpty
            ? null
            : _deskripsiController.text.trim(),
        tanggalJatuhTempo: due,
        kategori: widget.kategori,
        isSelesai: false,
        tanggalSelesai: null,
        createdAt: todayIso,
      );

      await DatabaseHelper.instance.insertTodo(todo);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil disimpan')),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFC62828);
    const headerRed2 = Color(0xFFE53935);

    final badgeText = widget.kategori.toUpperCase();
    final dueText = DateFormat('yyyy-MM-dd').format(_selectedDate);

    // Controller khusus untuk field tanggal (dibuat sekali per build, tapi aman karena readOnly).
    final dueController = TextEditingController(text: dueText);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          // Header gradient.
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryRed, headerRed2],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 86),

                // Header info (ikon + deskripsi singkat).
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    elevation: 0,
                    color: Colors.white.withOpacity(0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: Colors.white.withOpacity(0.25)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(_categoryIcon, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _categorySubtitle,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.92),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _accent.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.fromBorderSide(
                                BorderSide(color: Colors.white.withOpacity(0.18)),
                              ),
                            ),
                            child: Text(
                              badgeText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Form container.
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(22),
                        topRight: Radius.circular(22),
                      ),
                    ),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 98),
                      children: [
                        _sectionTitle('Detail'),
                        const SizedBox(height: 10),
                        _sectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('TANGGAL JATUH TEMPO'),
                              const SizedBox(height: 8),
                              TextField(
                                controller: dueController,
                                readOnly: true,
                                onTap: _pickDate,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.calendar_month),
                                  suffixIcon:
                                      const Icon(Icons.expand_more_rounded),
                                  hintText: 'Pilih tanggal',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _label('JUDUL TUGAS'),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _judulController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  hintText: 'Contoh: Kumpulkan laporan',
                                  prefixIcon:
                                      const Icon(Icons.edit_note_rounded),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _label('DESKRIPSI'),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _deskripsiController,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText: 'Jelaskan tugas...',
                                  alignLabelWithHint: true,
                                  prefixIcon:
                                      const Icon(Icons.subject_rounded),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Sticky bottom action.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.07),
                      blurRadius: 18,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _saveButtonColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(
                      _saving ? 'Menyimpan...' : 'Simpan',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Label kecil uppercase untuk form.
  Widget _label(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        letterSpacing: 0.8,
        color: Colors.grey.shade700,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        letterSpacing: 0.8,
        color: Colors.grey.shade700,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: child,
      ),
    );
  }
}
