import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../repositories/todo_repository.dart';

// enum ini digunakan untuk menentukan jenis filter yang sedang aktif (semua, aktif, atau selesai)
// kenapa di taruh di provider? karena ini adalah bagian dari state yang mempengaruhi tampilan UI,
// jadi masuk akal untuk dikelola di provider
enum FilterType { all, active, done }

class TodoProvider extends ChangeNotifier {
  final TodoRepository _repository = TodoRepository();
  // Instance repository untuk mengakses data,
  // kenapa instansi langsung di sini? karena kita hanya butuh satu instance repository
  // untuk seluruh provider, jadi kita bisa langsung membuatnya sebagai field di provider ini.
  //
  // tekmik ini juga memudahkan kita untuk mengelola dependensi, karena provider ini bertanggung jawab penuh
  // untuk mengelola data tugas, termasuk akses ke database melalui repository,
  // sehingga kita tidak perlu khawatir tentang manajemen dependensi di tempat lain dalam aplikasi kita.

  // ── State ────────────────────────────────────────────────────────────────
  List<Todo> _todos = [];
  bool _isLoading = false;
  String? _error;
  FilterType _filter = FilterType.all;
  String _searchQuery = '';
  Map<String, int> _stats = {'total': 0, 'done': 0, 'pending': 0};

  // ── Getters ──────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String? get error => _error;
  FilterType get filter => _filter;
  String get searchQuery => _searchQuery;
  Map<String, int> get stats => _stats;

  List<Todo> get todos {
    var result = _todos;

    // Filter by status
    switch (_filter) {
      case FilterType.active:
        result = result.where((t) => !t.isDone).toList();
        // where adalah method yang mengembalikan iterable, jadi kita perlu toList()
        // untuk mengubahnya kembali ke List<Todo>, dimana elemen t adalah setiap item dalam list _todos.
        // Kita memeriksa properti isDone dari setiap todo,
        // dan hanya menyertakan yang belum selesai (isDone == false) dalam hasil akhir.
        break;
      case FilterType.done:
        result = result.where((t) => t.isDone).toList();
        break;
      case FilterType.all:
        break;
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      // jika _searchQuery tidak kosong, kita akan melakukan filter tambahan berdasarkan pencarian.
      // Pertama, kita mengubah _searchQuery menjadi huruf kecil dengan toLowerCase()
      // untuk memastikan pencarian tidak case-sensitive.
      // Kemudian, kita menggunakan where untuk memeriksa setiap todo dalam result
      // dan menyertakan hanya yang judul atau deskripsinya mengandung query pencarian.
      // Kita juga mengubah title dan description menjadi huruf kecil untuk memastikan perbandingan yang konsisten.
      final q = _searchQuery.toLowerCase();
      // kita menyimpan hasil toLowerCase() dalam variabel q untuk digunakan dalam kondisi where.
      // Ini membuat kode lebih bersih dan menghindari pemanggilan toLowerCase() berulang pada _searchQuery.
      result = result
          .where(
            (t) =>
                t.title.toLowerCase().contains(q) ||
                t.description.toLowerCase().contains(q),
          )
          .toList();
    }

    return result;
  }

  // ── Load semua data ──────────────────────────────────────────────────────
  Future<void> load() async {
    _setLoading(true);
    try {
      _todos = await _repository.getAll(); // Ambil semua data dari repository
      _stats = await _repository.getStats(); // Ambil statistik dari repository
      _error = null;
    } catch (e) {
      _error = 'Gagal memuat data: $e';
      debugPrint('TodoProvider.load error: $e');
    } finally {
      _setLoading(false);
    }
  }

  // ── CREATE ───────────────────────────────────────────────────────────────
  Future<bool> add({
    required String title,
    String description = '',
    Priority priority = Priority.low,
  }) async {
    try {
      final todo = Todo.create(
        title: title,
        description: description,
        priority: priority,
      );
      final id = await _repository.insert(todo);
      final saved = todo.copyWith(id: id);
      // teknik copyWith untuk membuat salinan objek todo dengan ID yang sudah dihasilkan oleh database setelah insert.
      // Ini memungkinkan kita untuk memiliki objek Todo yang lengkap dengan ID
      // yang dapat digunakan untuk operasi selanjutnya seperti update atau delete.

      // Update lokal langsung tanpa reload penuh
      _todos.insert(0, saved);
      _stats['total'] = (_stats['total'] ?? 0) + 1;
      _stats['pending'] = (_stats['pending'] ?? 0) + 1;

      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menambah tugas: $e';
      debugPrint('TodoProvider.add error: $e');
      notifyListeners();
      return false;
    }
  }

  // ── UPDATE ───────────────────────────────────────────────────────────────
  Future<bool> update(Todo todo) async {
    try {
      await _repository.update(todo);

      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _todos[index] = todo;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal memperbarui tugas: $e';
      debugPrint('TodoProvider.update error: $e');
      notifyListeners();
      return false;
    }
  }

  // ── TOGGLE selesai ───────────────────────────────────────────────────────
  Future<void> toggleDone(Todo todo) async {
    final updated = todo.copyWith(isDone: !todo.isDone);

    // Optimistic update: ubah UI dulu, baru simpan ke DB
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _todos[index] = updated;
      _recalcStats();
      notifyListeners();
    }

    try {
      await _repository.toggleDone(todo.id!, updated.isDone);
    } catch (e) {
      // Rollback jika gagal
      if (index != -1) {
        _todos[index] = todo;
        _recalcStats();
        notifyListeners();
      }
      _error = 'Gagal memperbarui status: $e';
      debugPrint('TodoProvider.toggleDone error: $e');
    }
  }

  // ── DELETE ───────────────────────────────────────────────────────────────
  Future<bool> delete(int id) async {
    final index = _todos.indexWhere((t) => t.id == id);
    final backup = index != -1 ? _todos[index] : null;

    // Optimistic update
    if (index != -1) {
      _todos.removeAt(index);
      _recalcStats();
      notifyListeners();
    }

    try {
      await _repository.delete(id);
      return true;
    } catch (e) {
      // Rollback
      if (backup != null && index != -1) {
        _todos.insert(index, backup);
        _recalcStats();
        notifyListeners();
      }
      _error = 'Gagal menghapus tugas: $e';
      debugPrint('TodoProvider.delete error: $e');
      return false;
    }
  }

  // ── DELETE tugas yang sudah selesai ─────────────────────────────────────
  Future<void> deleteCompleted() async {
    try {
      await _repository.deleteCompleted();
      _todos.removeWhere((t) => t.isDone);
      _recalcStats();
      notifyListeners();
    } catch (e) {
      _error = 'Gagal menghapus tugas selesai: $e';
      notifyListeners();
    }
  }

  // ── FILTER & SEARCH ──────────────────────────────────────────────────────
  void setFilter(FilterType filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ── Helper privat ────────────────────────────────────────────────────────
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _recalcStats() {
    final done = _todos.where((t) => t.isDone).length;
    _stats = {
      'total': _todos.length,
      'done': done,
      'pending': _todos.length - done,
    };
  }
}

/// NOTE: 
/// notifyListeners() adalah method yang digunakan untuk memberi tahu 
/// semua widget yang mendengarkan provider ini bahwa ada perubahan pada state, 
/// sehingga mereka dapat membangun ulang (rebuild) dengan data terbaru. 
/// Dalam kasus ini, ketika _isLoading diubah, 
/// kita ingin semua widget yang menggunakan provider ini untuk 
/// memperbarui tampilannya sesuai dengan status loading yang baru.
