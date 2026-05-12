import 'dart:async';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/todo_model.dart';

/// Singleton helper untuk seluruh operasi SQLite aplikasi.
///
/// Tanggung jawab utama:
/// - Inisialisasi DB + pembuatan tabel (sekali saat pertama kali DB dibuat).
/// - CRUD tabel `todos`.
/// - Baca/tulis tabel `settings` (login & password).
class DatabaseHelper {
  /// Konstruktor private agar hanya ada 1 instance.
  DatabaseHelper._internal();

  /// Akses global singleton.
  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Nama file database lokal.
  static const String _dbName = 'agenda_nusantara.db';

  /// Versi skema, naikkan jika melakukan perubahan struktur tabel.
  static const int _dbVersion = 1;

  Database? _db;

  /// Getter database: akan auto-init jika belum pernah dibuka.
  Future<Database> get database async {
    _db ??= await initDb();
    return _db!;
  }

  /// Inisialisasi DB dan membuat tabel saat onCreate.
  Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        // Tabel utama tugas.
        await db.execute('''
CREATE TABLE todos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  judul TEXT NOT NULL,
  deskripsi TEXT,
  tanggal_jatuh_tempo TEXT NOT NULL,
  kategori TEXT NOT NULL CHECK(kategori IN ('penting', 'biasa')),
  is_selesai INTEGER NOT NULL DEFAULT 0,
  tanggal_selesai TEXT,
  created_at TEXT NOT NULL
);
''');

        // Tabel key-value untuk konfigurasi sederhana.
        await db.execute('''
CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
''');

        // Default credential untuk login lokal.
        await db.insert('settings', {'key': 'username', 'value': 'user'});
        await db.insert('settings', {'key': 'password', 'value': 'user'});

        // Nama tampilan (untuk sapaan di beranda).
        await db.insert(
          'settings',
          {'key': 'display_name', 'value': 'Christian Fernando'},
        );
      },
    );
  }

  /// Menyimpan todo baru ke DB.
  Future<int> insertTodo(Todo todo) async {
    final db = await database;
    return db.insert(
      'todos',
      todo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Mengambil semua todo.
  Future<List<Todo>> getAllTodos() async {
    final db = await database;
    final maps = await db.query('todos', orderBy: 'created_at DESC');
    return maps.map(Todo.fromMap).toList();
  }

  /// Update status selesai/belum selesai.
  ///
  /// Jika `isSelesai == true` maka `tanggal_selesai` diisi tanggal hari ini,
  /// jika `false` maka di-set null.
  Future<void> updateTodoStatus(int id, bool isSelesai) async {
    final db = await database;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await db.update(
      'todos',
      {
        'is_selesai': isSelesai ? 1 : 0,
        'tanggal_selesai': isSelesai ? today : null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Total todo dengan status selesai.
  Future<int> getTotalSelesai() async {
    final db = await database;
    final res = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM todos WHERE is_selesai = 1'),
    );
    return res ?? 0;
  }

  /// Total todo dengan status belum selesai.
  Future<int> getTotalBelumSelesai() async {
    final db = await database;
    final res = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM todos WHERE is_selesai = 0'),
    );
    return res ?? 0;
  }

  /// Rekap todo selesai per hari.
  ///
  /// key = tanggal 'yyyy-MM-dd', value = jumlah tugas selesai pada tanggal tsb
  Future<Map<String, int>> getSelesaiPerHari() async {
    final db = await database;
    final rows = await db.rawQuery('''
SELECT tanggal_selesai as tgl, COUNT(*) as jumlah
FROM todos
WHERE is_selesai = 1 AND tanggal_selesai IS NOT NULL
GROUP BY tanggal_selesai
ORDER BY tanggal_selesai ASC
''');

    final map = <String, int>{};
    for (final r in rows) {
      final key = r['tgl'] as String?;
      final val = (r['jumlah'] as int?) ?? 0;
      if (key != null) map[key] = val;
    }
    return map;
  }

  /// Membaca nilai setting berdasarkan key.
  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  /// Menyimpan nilai setting (upsert).
  Future<void> updateSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
