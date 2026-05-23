# sqflite_app_sample

<div align="center">

# 📝 Tugasku

**Aplikasi todo list Flutter dengan local database SQLite**

Implementasi best practice Flutter SQFlite: **singleton DB helper**, **repository pattern**, **provider state management**, dan **optimistic update**.

</div>

---

## ✨ Fitur

| Fitur | Keterangan |
|---|---|
| ✅ CRUD lengkap | Tambah, lihat, edit, hapus tugas |
| ⚡ Optimistic update | UI berubah langsung, rollback otomatis jika DB gagal |
| 🔍 Search real-time | Cari berdasarkan judul atau deskripsi |
| 🏷️ Filter status | Semua / Aktif / Selesai |
| 🎯 Prioritas | Rendah / Sedang / Tinggi |
| 👆 Swipe to delete | Geser card ke kiri untuk hapus |
| 📊 Statistik | Total, selesai, dan pending |
| 🌙 Dark mode | Otomatis mengikuti preferensi sistem |
| 🔄 Migrasi DB | `onUpgrade` siap untuk versi berikutnya |

---

## 🏗️ Arsitektur

Project ini menggunakan **layered architecture** untuk memisahkan tanggung jawab setiap komponen:

```
lib/
├── main.dart                       # Entry point, setup Provider
├── app_theme.dart                  # Light & dark theme (Material 3)
│
├── models/
│   └── todo.dart                   # Data model + enum Priority
│
├── database/
│   └── db_helper.dart              # Singleton koneksi SQLite
│
├── repositories/
│   └── todo_repository.dart        # Semua operasi CRUD ke database
│
├── providers/
│   └── todo_provider.dart          # State management (ChangeNotifier)
│
├── screens/
│   └── home_screen.dart            # UI utama + filter + search
│
└── widgets/
    ├── todo_card.dart              # Card item dengan swipe-to-delete
    └── todo_form_sheet.dart        # Bottom sheet tambah/edit tugas
```

```
┌─────────────┐     ┌──────────────┐     ┌────────────────┐     ┌──────────┐
│   UI/Screen │ ──▶ │   Provider   │ ──▶ │   Repository   │ ──▶ │ DbHelper │
│  (widgets)  │ ◀── │ChangeNotifier│ ◀── │  (CRUD logic)  │ ◀── │ SQLite   │
└─────────────┘     └──────────────┘     └────────────────┘     └──────────┘
```

---

## 🚀 Cara Menjalankan

**Prasyarat:** Flutter SDK 3.x sudah terinstall ([panduan instalasi](https://docs.flutter.dev/get-started/install))

```bash
# 1. Clone repository
git clone https://github.com/username/flutter-sqflite-todo.git
cd flutter-sqflite-todo

# 2. Install dependency
flutter pub get

# 3. Jalankan di emulator atau device
flutter run

# 4. (Opsional) Jalankan unit test
flutter test
```

---

## 📦 Dependencies

```yaml
dependencies:
  sqflite: ^2.3.0   # Local database SQLite
  path: ^1.9.0      # Path helper untuk lokasi database
  provider: ^6.1.2  # State management
  intl: ^0.19.0     # Format tanggal
```

---

## 💡 Konsep Utama

### 1. Singleton DbHelper
Satu instance koneksi database digunakan di seluruh app untuk menghindari kebocoran resource.

```dart
// Selalu akses melalui instance, bukan membuat objek baru
final db = await DbHelper.instance.database;
```

### 2. Parameterized Query
Selalu gunakan `whereArgs` untuk menghindari SQL injection.

```dart
// ✅ Aman
db.query('todos', where: 'id = ?', whereArgs: [id]);

// ❌ Berbahaya
db.rawQuery('SELECT * FROM todos WHERE id = $id');
```

### 3. Optimistic Update
UI diperbarui terlebih dahulu sebelum operasi database selesai, lalu di-rollback jika terjadi error.

```dart
// 1. Update UI dulu agar terasa responsif
_todos[index] = updated;
notifyListeners();

// 2. Simpan ke database
await _repository.update(updated);

// 3. Rollback otomatis jika DB gagal
```

### 4. Batch Insert
Untuk insert banyak data sekaligus, gunakan `batch()` yang jauh lebih efisien dari loop insert biasa.

```dart
final batch = db.batch();
for (final todo in todos) {
  batch.insert('todos', todo.toMap());
}
await batch.commit(noResult: true); // Satu transaksi, bukan N transaksi
```

### 5. Migrasi Database
Gunakan `onUpgrade` untuk menambah kolom atau tabel baru tanpa menghapus data pengguna.

```dart
Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    await db.execute('ALTER TABLE todos ADD COLUMN due_date TEXT');
  }
}
```

---

## 🤝 Kontribusi

Pull request sangat terbuka! Untuk perubahan besar, buka issue terlebih dahulu untuk mendiskusikan apa yang ingin diubah.

---

## 📄 Lisensi

Didistribusikan di bawah lisensi **Apache License 2.0**. Lihat file [`LICENSE`](LICENSE) untuk informasi lebih lanjut.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
