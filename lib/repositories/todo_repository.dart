// lib/repositories/todo_repository.dart

import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/todo.dart';

class TodoRepository {
  final DbHelper _helper = DbHelper.instance;

  // ── CREATE ───────────────────────────────────────────────────────────────
  Future<int> insert(Todo todo) async {
    // Validasi sederhana: pastikan title tidak kosong
    // Future ini mengembalikan ID dari todo yang baru saja dibuat, yang dihasilkan oleh database.
    // Dengan cara ini, kita bisa langsung mendapatkan ID dari todo yang baru saja dibuat,
    // yang sangat berguna untuk operasi selanjutnya seperti update atau delete.
    //
    // ConflictAlgorithm.replace digunakan untuk menggantikan data yang sudah ada jika terjadi konflik
    // (misalnya, jika ID sudah ada).

    final db = await _helper.database;
    return db.insert(
      DbHelper.tableName,
      todo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ── READ: semua todo dengan filter opsional ──────────────────────────────
  Future<List<Todo>> getAll({bool? isDone, Priority? priority}) async {
    // Bangun query dinamis berdasarkan filter yang diberikan
    // Jika tidak ada filter, kembalikan semua todo
    // Jika isDone diberikan, tambahkan kondisi untuk filter berdasarkan status selesai
    // Jika priority diberikan, tambahkan kondisi untuk filter berdasarkan prioritas
    //
    // Kita akan menggunakan parameter opsional untuk menentukan kondisi WHERE dalam query SQL.
    // Jika isDone tidak null, kita akan menambahkan kondisi untuk memfilter berdasarkan status selesai.
    // Jika priority tidak null, kita akan menambahkan kondisi untuk memfilter berdasarkan prioritas.
    // Dengan cara ini, kita dapat dengan mudah mendapatkan daftar todo yang sesuai dengan kriteria yang diinginkan.
    //
    // method ini di panggil oleh provider untuk mendapatkan data yang sudah difilter sesuai kebutuhan,
    // sehingga provider tidak perlu melakukan filter lagi setelah mendapatkan data dari repository.
    // Dengan cara ini, kita bisa mengurangi beban kerja pada provider dan membuatnya lebih efisien.
    final db = await _helper.database;

    // Bangun kondisi WHERE secara dinamis
    final conditions = <String>[];
    // kita menggunakan list conditions untuk menyimpan kondisi-kondisi yang akan digunakan
    // dalam klausa WHERE. Kita akan menambahkan kondisi ke dalam list ini
    // berdasarkan parameter yang diberikan (isDone dan priority).
    //
    final args = <dynamic>[];
    // kita menggunakan list args untuk menyimpan nilai-nilai yang akan digunakan
    // sebagai argumen dalam klausa WHERE.
    // Nilai-nilai ini akan menggantikan tanda tanya (?) dalam kondisi yang kita tambahkan ke list conditions.
    // Dengan cara ini, kita bisa menjaga keamanan query dan mencegah SQL injection.

    if (isDone != null) {
      // jika isDone tidak null, kita tambahkan kondisi untuk memfilter berdasarkan status selesai.
      // Kita menggunakan parameter isDone untuk menentukan apakah kita ingin
      // memfilter tugas yang sudah selesai (isDone == true) atau yang belum selesai (isDone == false).
      // Kita menambahkan kondisi ke dalam list conditions dan nilai yang sesuai ke dalam list args.
      conditions.add('${DbHelper.colIsDone} = ?');
      args.add(isDone ? 1 : 0);
    }
    if (priority != null) {
      // jika priority tidak null, kita tambahkan kondisi untuk memfilter berdasarkan prioritas.
      // Kita menggunakan parameter priority untuk menentukan prioritas yang ingin kita filter.
      // Kita menambahkan kondisi ke dalam list conditions dan nilai yang sesuai
      // (menggunakan metode value dari enum Priority) ke dalam list args.
      conditions.add('${DbHelper.colPriority} = ?');
      args.add(priority.value);
    }

    final maps = await db.query(
      DbHelper.tableName,
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${DbHelper.colCreatedAt} DESC',
    );
    // kita menggunakan kondisi WHERE yang dibangun secara dinamis berdasarkan filter yang diberikan.
    // Jika tidak ada filter, kita set where dan whereArgs ke null untuk mendapatkan semua data.
    // Jika ada filter, kita gabungkan kondisi-kondisi dalam list conditions dengan ' AND ' untuk membentuk klausa WHERE yang lengkap,
    // dan kita gunakan list args sebagai argumen untuk menggantikan tanda tanya (?) dalam kondisi tersebut.

    return maps.map(Todo.fromMap).toList();
  }

  // ── READ: satu todo berdasarkan ID ───────────────────────────────────────
  Future<Todo?> getById(int id) async {
    // method ini digunakan untuk mendapatkan satu todo berdasarkan ID-nya.
    // Ini berguna setelah kita melakukan insert untuk mendapatkan data lengkap
    // dari todo yang baru saja dibuat, termasuk ID yang dihasilkan oleh database.
    // Dengan cara ini, kita bisa langsung mendapatkan objek Todo yang lengkap
    // setelah menambahkannya ke database, tanpa perlu melakukan query tambahan
    // untuk mencari berdasarkan title atau kriteria lain yang mungkin tidak unik.
    //
    // Method ini dipanggil di provider setelah melakukan insert
    // untuk mendapatkan data lengkap dari todo yang baru saja dibuat,
    // termasuk ID yang dihasilkan oleh database.
    // Dengan cara ini, kita bisa langsung mendapatkan objek Todo
    // yang lengkap setelah menambahkannya ke database,
    // tanpa perlu melakukan query tambahan untuk mencari berdasarkan title
    // atau kriteria lain yang mungkin tidak unik.
    final db = await _helper.database;
    final maps = await db.query(
      DbHelper.tableName,
      where: '${DbHelper.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Todo.fromMap(maps.first);
  }

  // ── SEARCH ───────────────────────────────────────────────────────────────
  Future<List<Todo>> search(String query) async {
    // method ini digunakan untuk melakukan pencarian berdasarkan query yang diberikan.
    // Kita akan mencari di kolom title dan description untuk menemukan todo yang sesuai dengan query pencarian.
    // Dengan cara ini, kita bisa memberikan fitur pencarian yang lebih fleksibel kepada pengguna,
    // memungkinkan mereka untuk menemukan tugas berdasarkan kata kunci yang ada di judul atau deskripsi.
    //
    // Method ini dipanggil di provider ketika pengguna melakukan pencarian.
    // Provider akan meneruskan query pencarian ke repository,
    // dan repository akan mengembalikan daftar todo yang sesuai dengan query tersebut.
    // Dengan cara ini, kita bisa memberikan fitur pencarian yang lebih fleksibel kepada pengguna,
    // memungkinkan mereka untuk menemukan tugas berdasarkan kata kunci yang ada di judul atau deskripsi.
    if (query.trim().isEmpty) return getAll();
    final db = await _helper.database;
    final maps = await db.query(
      DbHelper.tableName,
      where: '${DbHelper.colTitle} LIKE ? OR ${DbHelper.colDescription} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: '${DbHelper.colCreatedAt} DESC',
    );
    return maps.map(Todo.fromMap).toList();
  }

  // ── UPDATE ───────────────────────────────────────────────────────────────
  Future<int> update(Todo todo) async {
    // method ini digunakan untuk memperbarui data todo yang sudah ada di database.
    // Kita akan menggunakan ID dari todo untuk menentukan baris mana yang akan diperbarui,
    // dan kita akan mengupdate semua kolom dengan data baru dari objek todo yang diberikan.
    // Dengan cara ini, kita bisa memastikan bahwa data di database selalu sinkron
    // dengan data yang kita miliki di aplikasi,
    // terutama setelah pengguna melakukan perubahan pada tugas yang sudah ada.
    //
    // Method ini dipanggil di provider ketika pengguna melakukan perubahan pada todo yang sudah ada,
    // seperti mengedit judul, deskripsi, atau prioritas.
    // Provider akan membuat objek Todo baru dengan data yang diperbarui,
    // dan kemudian memanggil method update di repository untuk menyimpan perubahan tersebut ke database.
    assert(todo.id != null, 'Todo harus memiliki ID untuk di-update');
    final db = await _helper.database;
    return db.update(
      DbHelper.tableName,
      todo.toMap(),
      where: '${DbHelper.colId} = ?',
      whereArgs: [todo.id],
    );
  }

  // ── UPDATE: toggle isDone saja (lebih efisien) ───────────────────────────
  Future<int> toggleDone(int id, bool isDone) async {
    // method ini digunakan untuk mengubah status selesai (isDone)
    // dari sebuah todo tanpa mengupdate kolom lainnya.
    // Ini lebih efisien karena hanya memperbarui satu kolom saja.
    // Kita akan menggunakan ID dari todo untuk menentukan baris mana yang akan diperbarui,
    // dan kita akan mengupdate kolom is_done dengan nilai baru berdasarkan parameter isDone yang diberikan.
    // Dengan cara ini, kita bisa dengan cepat mengubah status selesai
    // dari sebuah tugas tanpa perlu mengambil data lengkap dari todo tersebut terlebih dahulu.
    //
    // Method ini dipanggil di provider ketika pengguna menandai
    // sebuah tugas sebagai selesai atau belum selesai.
    // Dengan cara ini, kita bisa dengan cepat mengubah status selesai
    // dari sebuah tugas tanpa perlu mengambil data lengkap dari todo tersebut terlebih dahulu,
    // sehingga membuat aplikasi lebih responsif saat pengguna melakukan toggle status selesai.
    final db = await _helper.database;
    return db.update(
      DbHelper.tableName,
      {DbHelper.colIsDone: isDone ? 1 : 0},
      where: '${DbHelper.colId} = ?',
      whereArgs: [id],
    );
  }

  // ── DELETE ───────────────────────────────────────────────────────────────
  Future<int> delete(int id) async {
    // method ini digunakan untuk menghapus sebuah todo berdasarkan ID-nya.
    // Kita akan menggunakan ID dari todo untuk menentukan baris mana yang akan dihapus dari database.
    // Dengan cara ini, kita bisa memberikan fitur penghapusan tugas kepada pengguna,
    // memungkinkan mereka untuk mengelola daftar tugas mereka dengan lebih baik
    // dan menghapus tugas yang sudah tidak diperlukan lagi.
    //
    // Method ini dipanggil di provider ketika pengguna memilih untuk menghapus sebuah tugas.
    // Dengan cara ini, kita bisa memberikan fitur penghapusan tugas kepada pengguna,
    // memungkinkan mereka untuk mengelola daftar tugas mereka dengan lebih baik
    // dan menghapus tugas yang sudah tidak diperlukan lagi.
    final db = await _helper.database;
    return db.delete(
      DbHelper.tableName,
      where: '${DbHelper.colId} = ?',
      whereArgs: [id],
    );
  }

  // ── DELETE: semua todo yang sudah selesai ────────────────────────────────
  Future<int> deleteCompleted() async {
    // method ini digunakan untuk menghapus semua todo yang sudah selesai (isDone == true) dari database.
    // Kita akan melakukan query delete dengan kondisi untuk memfilter hanya tugas yang sudah selesai.
    // Dengan cara ini, kita bisa memberikan fitur yang memungkinkan pengguna untuk
    // dengan mudah membersihkan daftar tugas mereka dari tugas-tugas yang sudah tidak diperlukan lagi,
    // sehingga menjaga daftar tetap rapi dan terorganisir.
    //
    // Method ini dipanggil di provider ketika pengguna memilih untuk menghapus semua tugas yang sudah selesai.
    // Dengan cara ini, kita bisa memberikan fitur yang memungkinkan pengguna untuk
    // dengan mudah membersihkan daftar tugas mereka dari tugas-tugas yang sudah tidak diperlukan lagi,
    // sehingga menjaga daftar tetap rapi dan terorganisir.
    final db = await _helper.database;
    return db.delete(
      DbHelper.tableName,
      where: '${DbHelper.colIsDone} = ?',
      whereArgs: [1],
    );
  }

  // ── BATCH insert (performa lebih baik untuk data banyak) ─────────────────
  Future<void> insertMany(List<Todo> todos) async {
    // method ini digunakan untuk melakukan insert banyak data sekaligus ke database menggunakan batch.
    // Ini jauh lebih efisien daripada melakukan insert satu per satu,
    // terutama jika kita memiliki banyak data yang perlu disimpan.
    // Kita akan membuat batch baru, menambahkan semua operasi insert ke dalam batch,
    // dan kemudian commit batch tersebut untuk mengeksekusi semua operasi sekaligus.
    // Dengan cara ini, kita bisa meningkatkan performa aplikasi saat menyimpan banyak tugas sekaligus.
    //
    // Method ini bisa dipanggil di provider ketika kita ingin melakukan import data dari sumber eksternal,
    // atau ketika kita ingin menyimpan banyak tugas sekaligus setelah melakukan perubahan besar pada daftar tugas.
    // Dengan cara ini, kita bisa meningkatkan performa aplikasi saat menyimpan banyak tugas sekaligus,
    // sehingga memberikan pengalaman pengguna yang lebih baik.
    final db = await _helper.database;
    final batch = db.batch();
    for (final todo in todos) {
      batch.insert(DbHelper.tableName, todo.toMap());
    }
    await batch.commit(noResult: true);
  }

  // ── STATISTIK ────────────────────────────────────────────────────────────
  Future<Map<String, int>> getStats() async {
    // method ini digunakan untuk mendapatkan statistik tentang jumlah total tugas,
    // jumlah tugas yang sudah selesai, dan jumlah tugas yang masih pending.
    // Kita akan melakukan query ke database untuk menghitung jumlah total tugas
    // dan jumlah tugas yang sudah selesai,
    // kemudian kita akan menghitung jumlah tugas yang masih pending
    // dengan mengurangi jumlah tugas yang sudah selesai dari jumlah total tugas.
    // Dengan cara ini, kita bisa memberikan informasi statistik yang berguna
    // kepada pengguna tentang status tugas mereka.
    //
    // Method ini dipanggil di provider untuk mendapatkan statistik yang akan ditampilkan di UI,
    // seperti jumlah total tugas, jumlah tugas yang sudah selesai, dan jumlah tugas yang masih pending.
    // Dengan cara ini, kita bisa memberikan informasi statistik yang berguna
    // kepada pengguna tentang status tugas mereka, sehingga mereka bisa lebih mudah memantau
    // dan mengelola tugas-tugas mereka.
    final db = await _helper.database;
    final total =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbHelper.tableName}'),
        ) // Jika tabel kosong, COUNT(*) akan mengembalikan 0, jadi kita aman tanpa perlu null check tambahan
        ??
        0; // Pastikan total tidak null, jika null berarti 0
    final done =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DbHelper.tableName} WHERE ${DbHelper.colIsDone} = 1', // Hitung jumlah tugas yang sudah selesai,
          ),
        ) ??
        0;
    return {'total': total, 'done': done, 'pending': total - done};
  }
}
