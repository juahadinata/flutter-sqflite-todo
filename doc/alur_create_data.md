**Diagram ini menunjukkan seluruh perjalanan dari tombol `+` hingga tugas muncul di layar, dibagi 4 lapisan:**
- **UI** — `FloatingActionButton.onPressed()` memanggil `_openForm()`, yang membuka `TodoFormSheet` via `showModalBottomSheet()`. Saat user tekan Simpan, `_submit()` memvalidasi form lalu mengembalikan data lewat `Navigator.pop(result)`.
- **Provider** — `TodoProvider.add()` menerima data, memanggil `Todo.create()` untuk membuat objek model baru (dengan `id=null` dan `createdAt=now`), lalu meneruskan ke repository.
- **Repository** — `TodoRepository.insert()` memanggil `todo.toMap()` untuk mengubah objek Dart menjadi `Map<String, dynamic>` yang bisa dibaca SQLite, lalu meneruskan ke DB helper.
- **Database** — `DbHelper.instance.database` memberikan koneksi singleton, lalu `db.insert()` menjalankan `INSERT INTO todos` ke file `tugasku.db`.
- **Alur balik (garis hijau putus-putus)** — SQLite mengembalikan `id` integer → repository meneruskan ke provider → provider memanggil `todo.copyWith(id: id)` untuk menyimpan todo dengan ID aslinya → `_todos.insert(0, saved)` menambahkan ke list → `notifyListeners()` memicu rebuild → `ListView` di UI memperbarui tampilan.

