// lib/models/todo.dart

enum Priority { low, medium, high }
// Ekstensi untuk mendapatkan label dan nilai dari enum Priority
// enum ini memudahkan kita untuk mengelola prioritas tugas
// dengan cara yang lebih terstruktur,
// serta memudahkan penyimpanan di database SQLite dengan menggunakan nilai integer.

/// kenapa pake extension? karena kita ingin menambahkan method tambahan
/// (label dan value) ke enum Priority tanpa harus mengubah definisi enum itu sendiri.
/// karena enum di Dart tidak bisa memiliki method atau properti tambahan secara langsung,
/// kita menggunakan extension untuk menambahkan fungsionalitas tersebut
/// dengan cara yang bersih dan terpisah dari definisi enum utama.
extension PriorityExtension on Priority {
  // Mendapatkan label untuk setiap nilai enum
  // label ini akan digunakan untuk menampilkan teks yang sesuai di UI berdasarkan nilai enum
  String get label {
    switch (this) {
      case Priority.low:
        return 'Rendah';
      case Priority.medium:
        return 'Sedang';
      case Priority.high:
        return 'Tinggi';
    }
  }

  int get value {
    // Mendapatkan nilai integer untuk setiap nilai enum (untuk penyimpanan di database)
    // teknik ini memudahkan kita untuk menyimpan enum sebagai integer di SQLite
    switch (this) {
      case Priority.low:
        return 0;
      case Priority.medium:
        return 1;
      case Priority.high:
        return 2;
    }
  }

  static Priority fromValue(int value) {
    // Mendapatkan enum Priority dari nilai integer (dari database)
    // teknik ini memudahkan kita untuk mengonversi nilai integer dari database kembali ke enum
    switch (value) {
      case 1:
        return Priority.medium;
      case 2:
        return Priority.high;
      default:
        return Priority.low;
    }
  }
}

class Todo {
  final int? id;
  final String title;
  final String description;
  final bool isDone;
  final Priority priority;
  final DateTime createdAt;

  const Todo({
    this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
    this.priority = Priority.low,
    required this.createdAt,
  });

  // Factory constructor untuk membuat Todo baru dengan nilai default
  // dan tanggal pembuatan otomatis
  // ini memudahkan kita untuk membuat instance Todo baru dengan hanya memberikan judul,
  // sementara field lainnya akan diisi dengan nilai default atau tanggal saat ini secara otomatis.
  // teknik ini juga membantu menjaga konsistensi data dan mengurangi boilerplate saat membuat tugas baru.
  factory Todo.create({
    required String title,
    String description = '',
    Priority priority = Priority.low,
  }) {
    return Todo(
      title: title,
      description: description,
      priority: priority,
      createdAt: DateTime.now(),
    );
  }

  // Konversi dari Map (hasil query SQLite)
  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      isDone: (map['is_done'] as int) == 1,
      priority: PriorityExtension.fromValue(map['priority'] as int? ?? 0),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Konversi ke Map (untuk insert/update)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      // kenapa ada pengecekan id? karena saat insert, id belum ada (null),
      // tapi saat update, id harus disertakan untuk menentukan record yang akan diupdate.
      'title': title,
      'description': description,
      'is_done': isDone ? 1 : 0,
      // SQLite tidak memiliki tipe boolean, jadi kita simpan sebagai integer (0 atau 1)
      'priority': priority.value,
      'created_at': createdAt.toIso8601String(),
      // kenapa menggunakan toIso8601String()? karena SQLite tidak memiliki tipe data DateTime,
      // jadi kita menyimpan tanggal sebagai string dalam format ISO 8601
      // yang mudah di-parse kembali ke DateTime saat membaca dari database.
    };
  }

  // copyWith untuk update sebagian field
  Todo copyWith({
    int? id,
    String? title,
    String? description,
    bool? isDone,
    Priority? priority,
    DateTime? createdAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'Todo(id: $id, title: $title, isDone: $isDone, priority: $priority)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Todo && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
