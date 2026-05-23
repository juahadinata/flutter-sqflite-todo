import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  // --- Singleton Pattern --------------------
  DbHelper._();
  // Konstruktor privat untuk mencegah instansiasi langsung

  static final DbHelper instance = DbHelper._();
  // Instance tunggal yang dapat diakses secara global

  static Database? _db; // Variabel untuk menyimpan instance database

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }
  // Getter untuk mendapatkan instance database, dengan inisialisasi jika belum ada
  // method ini dipanggil oleh repository untuk mendapatkan akses ke database,
  // dan memastikan bahwa hanya ada satu instance database yang digunakan di seluruh aplikasi,
  // sehingga kita bisa mengelola koneksi dengan lebih efisien
  // dan mencegah masalah yang mungkin timbul dari membuka banyak koneksi ke database.

  // ── Nama tabel dan kolom ─────────────────────────────────────────────────
  static const String tableName = 'todos';
  // nama tabel untuk menyimpan data tugas

  static const String colId = 'id';
  // kolom id sebagai primary key dengan auto-increment

  static const String colTitle = 'title';
  // kolom title untuk menyimpan judul tugas, tidak boleh null

  static const String colDescription = 'description';
  // kolom description untuk menyimpan deskripsi tugas, tidak boleh null, default ''

  static const String colIsDone = 'is_done';
  // kolom is_done untuk menyimpan status selesai (0 atau 1), tidak boleh null, default 0

  static const String colPriority = 'priority';
  // kolom priority untuk menyimpan prioritas tugas, tidak boleh null, default 0

  static const String colCreatedAt = 'created_at';
  // kolom created_at untuk menyimpan tanggal pembuatan tugas, tidak boleh null

  static const int _dbVersion = 1;
  // versi database, penting untuk migrasi di masa depan

  // --- Inisialisasi datbase ----------------------------
  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'tugasku.db');

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }
  // method ini digunakan untuk membuka atau membuat database dengan nama 'tugasku.db' di lokasi yang sesuai pada perangkat.
  // Kita juga menentukan versi database dan menyediakan callback untuk menangani pembuatan, migrasi, dan konfigurasi database.
  // Dengan cara ini, kita bisa memastikan bahwa database kita siap digunakan dengan skema yang benar,
  // dan kita juga bisa menangani perubahan skema di masa depan dengan mudah melalui migrasi versi database.
  //
  // kita menggunakan openDatabase untuk membuka atau membuat database
  // dengan nama 'tugasku.db' di lokasi yang sesuai pada perangkat.
  // Kita juga menentukan versi database dan menyediakan callback
  // untuk menangani pembuatan, migrasi, dan konfigurasi database.

  // Aktifkan foreign key support
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }
  // ini penting untuk memastikan bahwa jika kita memiliki tabel yang saling terkait
  // (misalnya, jika kita menambahkan fitur kategori atau tag di masa depan),
  // kita bisa menjaga integritas data dengan menggunakan foreign key.

  // ── Skema tabel ──────────────────────────────────────────────────────────
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        $colId          INTEGER PRIMARY KEY AUTOINCREMENT,
        $colTitle       TEXT    NOT NULL,
        $colDescription TEXT    NOT NULL DEFAULT '',
        $colIsDone      INTEGER NOT NULL DEFAULT 0,
        $colPriority    INTEGER NOT NULL DEFAULT 0,
        $colCreatedAt   TEXT    NOT NULL
      )
    ''');

    // Index untuk query filter is_done yang sering dipakai
    await db.execute(
      'CREATE INDEX idx_todos_is_done ON $tableName($colIsDone)',
    );
    // Index untuk sorting by created_at
    await db.execute(
      'CREATE INDEX idx_todos_created_at ON $tableName($colCreatedAt)',
    );
  }
  // skema tabel ini dirancang untuk menyimpan informasi tentang tugas-tugas yang akan dikelola dalam aplikasi.
  // Setiap kolom memiliki tipe data yang sesuai dengan jenis informasi yang disimpan,
  // dan beberapa kolom memiliki nilai default untuk memastikan integritas data.
  // Selain itu, kita juga membuat index pada kolom is_done dan created_at
  // untuk meningkatkan performa query yang sering digunakan dalam aplikasi,
  // seperti memfilter tugas berdasarkan status selesai atau mengurutkan tugas berdasarkan tanggal pembuatan.

  // ── Migrasi versi database ───────────────────────────────────────────────
  // Selalu gunakan ALTER TABLE, JANGAN DROP TABLE (data hilang!)
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Contoh migrasi ke versi 2: tambah kolom due_date
      // await db.execute(
      //   'ALTER TABLE $tableName ADD COLUMN due_date TEXT',
      // );
    }
  }

  // ── Tutup koneksi ────────────────────────────────────────────────────────
  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }

  // method close ini penting untuk memastikan bahwa kita tidak meninggalkan koneksi database terbuka yang tidak perlu,
  // yang bisa menyebabkan masalah performa atau bahkan kebocoran memori.
  // Dengan memanggil close() saat aplikasi tidak lagi membutuhkan akses ke database,
  // kita bisa menjaga sumber daya tetap efisien dan mencegah potensi masalah di masa depan.
}
