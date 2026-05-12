import 'package:flutter/material.dart';

import '../database/database_helper.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();

  final _passwordLamaController = TextEditingController();
  final _passwordBaruController = TextEditingController();

  bool _loading = true;
  bool _savingName = false;
  bool _savingPassword = false;

  @override
  void initState() {
    super.initState();
    _loadSetting();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _displayNameController.dispose();
    _passwordLamaController.dispose();
    _passwordBaruController.dispose();
    super.dispose();
  }

  Future<void> _loadSetting() async {
    setState(() => _loading = true);
    try {
      final username = await DatabaseHelper.instance.getSetting('username');
      final displayName =
          await DatabaseHelper.instance.getSetting('display_name');

      _usernameController.text = (username ?? '').toString();
      _displayNameController.text = (displayName ?? '').toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateDisplayName() async {
    if (_savingName) return;

    final newName = _displayNameController.text.trim();
    if (newName.isEmpty) {
      _snack('Nama tidak boleh kosong');
      return;
    }

    setState(() => _savingName = true);
    try {
      await DatabaseHelper.instance.updateSetting('display_name', newName);
      if (!mounted) return;
      _snack('Nama berhasil diperbarui');
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  Future<void> _updatePassword() async {
    if (_savingPassword) return;

    final oldPass = _passwordLamaController.text.trim();
    final newPass = _passwordBaruController.text.trim();

    if (oldPass.isEmpty || newPass.isEmpty) {
      _snack('Password lama dan baru wajib diisi');
      return;
    }

    setState(() => _savingPassword = true);
    try {
      final current =
          (await DatabaseHelper.instance.getSetting('password') ?? '').toString();

      if (oldPass != current) {
        _snack('Password lama salah');
        return;
      }

      await DatabaseHelper.instance.updateSetting('password', newPass);

      _passwordLamaController.clear();
      _passwordBaruController.clear();

      if (!mounted) return;
      _snack('Password berhasil diperbarui');
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFC62828);
    const headerRed2 = Color(0xFFE53935);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          Container(
            height: 240,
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
                const SizedBox(height: 92),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _headerCard(
                    username: _usernameController.text,
                    displayName: _displayNameController.text,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(22),
                        topRight: Radius.circular(22),
                      ),
                    ),
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                            children: [
                              _sectionTitle('Profil'),
                              const SizedBox(height: 10),
                              _sectionCard(
                                icon: Icons.badge_rounded,
                                title: 'Ganti Nama',
                                subtitle:
                                    'Nama ini akan dipakai di greeting Beranda.',
                                child: Column(
                                  children: [
                                    TextField(
                                      controller: _displayNameController,
                                      decoration: InputDecoration(
                                        labelText: 'Nama tampilan',
                                        prefixIcon:
                                            const Icon(Icons.person_rounded),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.red.shade700,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        onPressed:
                                            _savingName ? null : _updateDisplayName,
                                        icon: _savingName
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.4,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(Icons.save_rounded),
                                        label: Text(
                                          _savingName
                                              ? 'Menyimpan...'
                                              : 'Simpan Nama',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 18),
                              _sectionTitle('Keamanan'),
                              const SizedBox(height: 10),
                              _sectionCard(
                                icon: Icons.lock_reset_rounded,
                                title: 'Ganti Password',
                                subtitle: 'Pastikan password mudah diingat.',
                                child: Column(
                                  children: [
                                    TextField(
                                      controller: _passwordLamaController,
                                      obscureText: true,
                                      decoration: InputDecoration(
                                        labelText: 'Password lama',
                                        prefixIcon:
                                            const Icon(Icons.lock_rounded),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: _passwordBaruController,
                                      obscureText: true,
                                      decoration: InputDecoration(
                                        labelText: 'Password baru',
                                        prefixIcon:
                                            const Icon(Icons.key_rounded),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.red.shade700,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        onPressed: _savingPassword
                                            ? null
                                            : _updatePassword,
                                        icon: _savingPassword
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.4,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.verified_user_rounded,
                                              ),
                                        label: Text(
                                          _savingPassword
                                              ? 'Memproses...'
                                              : 'Perbarui Password',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 18),
                              _sectionTitle('Tentang Aplikasi'),
                              const SizedBox(height: 10),
                              _sectionCard(
                                icon: Icons.info_rounded,
                                title: 'NusaSchedule',
                                subtitle: 'Agenda offline berbasis SQLite',
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _infoRow('Mode', 'Offline-only'),
                                    const SizedBox(height: 8),
                                    _infoRow('Database', 'SQLite (sqflite)'),
                                    const SizedBox(height: 8),
                                    _infoRow('Versi', '1.0.0'),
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
        ],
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

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: Colors.red.shade700),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String left, String right) {
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        Text(
          right,
          style: TextStyle(color: Colors.grey.shade700),
        ),
      ],
    );
  }
}

class _headerCard extends StatelessWidget {
  final String username;
  final String displayName;

  const _headerCard({required this.username, required this.displayName});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white.withOpacity(0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withOpacity(0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.settings_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName.isEmpty ? 'Pengaturan' : displayName,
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
                    username.isEmpty ? 'Akun lokal' : 'Username: $username',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.92),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
