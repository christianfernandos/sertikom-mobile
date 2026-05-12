/// Model data Todo yang dipakai di UI dan database.
///
/// Catatan format:
/// - `tanggalJatuhTempo` & `tanggalSelesai` disimpan sebagai 'yyyy-MM-dd'
/// - `createdAt` disimpan ISO8601 string
class Todo {
  int? id;

  /// Judul tugas (wajib).
  String judul;

  /// Deskripsi tambahan (opsional).
  String? deskripsi;

  /// Tanggal jatuh tempo (yyyy-MM-dd).
  String tanggalJatuhTempo;

  /// Kategori: 'penting' atau 'biasa'.
  String kategori;

  /// Status selesai.
  bool isSelesai;

  /// Tanggal selesai (yyyy-MM-dd) bila sudah selesai.
  String? tanggalSelesai;

  /// Timestamp pembuatan (ISO8601).
  String createdAt;

  Todo({
    this.id,
    required this.judul,
    this.deskripsi,
    required this.tanggalJatuhTempo,
    required this.kategori,
    this.isSelesai = false,
    this.tanggalSelesai,
    required this.createdAt,
  });

  /// Konversi dari Map hasil query SQLite -> object Todo.
  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      deskripsi: map['deskripsi'] as String?,
      tanggalJatuhTempo: map['tanggal_jatuh_tempo'] as String,
      kategori: map['kategori'] as String,
      isSelesai: (map['is_selesai'] as int) == 1,
      tanggalSelesai: map['tanggal_selesai'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  /// Konversi object Todo -> Map untuk insert/update SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggal_jatuh_tempo': tanggalJatuhTempo,
      'kategori': kategori,
      'is_selesai': isSelesai ? 1 : 0,
      'tanggal_selesai': tanggalSelesai,
      'created_at': createdAt,
    };
  }
}
