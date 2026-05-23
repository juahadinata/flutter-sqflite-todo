// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_card.dart';
import '../widgets/todo_form_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildStats(context),
            _buildFilterChips(context),
            if (_showSearch) _buildSearchBar(context),
            Expanded(child: _buildList(context)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        tooltip: 'Tambah tugas',
        child: const Icon(Icons.add),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Selamat pagi'
        : hour < 15
        ? 'Selamat siang'
        : hour < 18
        ? 'Selamat sore'
        : 'Selamat malam';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(
                      context,
                    ).colorScheme.onBackground.withOpacity(0.5),
                  ),
                ),
                const Text(
                  'Tugasku',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(_showSearch ? Icons.search_off : Icons.search),
            tooltip: 'Cari tugas',
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchCtrl.clear();

                  context.read<TodoProvider>().setSearch('');
                  //? ketika pengguna menutup search bar, kita juga ingin menghapus teks pencarian yang ada
                  //? dan mengatur ulang filter pencarian di provider.
                  //? Dengan cara ini, kita bisa memastikan bahwa daftar tugas kembali ke kondisi semula tanpa filter pencarian,
                  //? sehingga pengguna bisa melihat semua tugas mereka lagi setelah menutup search bar.
                }
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) => _handleMenu(context, value),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'clear_done',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Hapus tugas selesai'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'reload',
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 18),
                    SizedBox(width: 10),
                    Text('Muat ulang'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Statistik ────────────────────────────────────────────────────────────
  Widget _buildStats(BuildContext context) {
    final stats = context.watch<TodoProvider>().stats;
    //? mendapatkan statistik dari provider untuk ditampilkan di UI.
    //? Statistik ini biasanya berisi informasi seperti jumlah total tugas,
    //? jumlah tugas yang sudah selesai, dan jumlah tugas yang masih pending.
    //? Dengan cara ini, kita bisa memberikan informasi yang berguna kepada pengguna
    //? tentang status tugas mereka secara keseluruhan,
    //? sehingga mereka bisa lebih mudah memantau dan mengelola tugas-tugas mereka.

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _StatChip(
            label: 'Semua',
            value: stats['total'] ?? 0,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'Selesai',
            value: stats['done'] ?? 0,
            color: const Color(0xFF1D9E75),
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'Pending',
            value: stats['pending'] ?? 0,
            color: const Color(0xFFEF9F27),
          ),
        ],
      ),
    );
  }

  // ── Filter chips ─────────────────────────────────────────────────────────
  Widget _buildFilterChips(BuildContext context) {
    final provider = context.watch<TodoProvider>();
    //? mendapatkan instance provider untuk mengakses filter saat ini
    //? dan mengubah filter ketika pengguna memilih salah satu filter chip.
    //
    //? Dengan cara ini, kita bisa memberikan fitur penyaringan tugas
    //? berdasarkan statusnya (semua, aktif, selesai)
    //? sehingga pengguna bisa dengan mudah melihat tugas-tugas
    //? yang sesuai dengan kebutuhan mereka.

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: FilterType.values.map((f) {
          final labels = {
            FilterType.all: 'Semua',
            FilterType.active: 'Aktif',
            FilterType.done: 'Selesai',
          };
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(labels[f]!),
              selected: provider.filter == f,
              // menentukan apakah chip ini dipilih berdasarkan filter saat ini di provider
              onSelected: (_) => provider.setFilter(f),
              // ketika chip dipilih, kita akan mengubah filter di provider
              // ke filter yang sesuai dengan chip tersebut
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Search bar ───────────────────────────────────────────────────────────
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: TextField(
        controller: _searchCtrl,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Cari tugas...',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    context.read<TodoProvider>().setSearch('');
                    //? ketika pengguna menekan tombol clear di search bar,
                    //? kita ingin menghapus teks pencarian yang ada dan mengatur ulang filter pencarian di provider.
                    //? Dengan cara ini, kita bisa memastikan bahwa daftar tugas kembali ke kondisi semula tanpa filter pencarian,
                    //? sehingga pengguna bisa melihat semua tugas mereka lagi setelah membersihkan search bar.
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),

        onChanged: (q) => context.read<TodoProvider>().setSearch(q),
        //? ketika teks di search bar berubah, kita ingin memperbarui filter pencarian di provider dengan teks yang baru.
        //? Dengan cara ini, kita bisa memberikan fitur pencarian tugas secara real-time,
        //? sehingga pengguna bisa dengan mudah menemukan tugas yang mereka cari berdasarkan judul atau deskripsi tugas.
      ),
    );
  }

  // ── Daftar tugas ─────────────────────────────────────────────────────────
  Widget _buildList(BuildContext context) {
    final provider = context.watch<TodoProvider>();
    //? mendapatkan instance provider untuk mengakses daftar tugas yang sudah difilter
    //? dan dicari berdasarkan status filter dan query pencarian saat ini.
    //? Dengan cara ini, kita bisa menampilkan daftar tugas yang sesuai dengan kriteria yang dipilih oleh pengguna,
    //? sehingga mereka bisa dengan mudah melihat dan mengelola tugas-tugas mereka.

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return _ErrorView(
        message: provider.error!,
        onRetry: () {
          provider.clearError();
          //? membersihkan pesan error di provider sebelum mencoba memuat ulang data,
          //? sehingga UI bisa kembali ke kondisi normal tanpa menampilkan pesan error yang lama.
          provider.load();
          //? memuat ulang data tugas dari database melalui provider,
          //? sehingga kita bisa mencoba kembali untuk mendapatkan data yang diperlukan untuk menampilkan daftar tugas.
          //? Dengan cara ini, kita bisa memberikan fitur pemulihan dari error yang terjadi saat memuat data,
          //? sehingga pengguna bisa dengan mudah mencoba lagi jika terjadi masalah.
        },
      );
    }

    final todos = provider.todos;
    if (todos.isEmpty) {
      return _EmptyView(filter: provider.filter);
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: todos.length,
        itemBuilder: (ctx, i) {
          final todo = todos[i];
          return TodoCard(
            key: ValueKey(todo.id),
            todo: todo,
            onToggle: () => provider.toggleDone(todo),
            onEdit: () => _openForm(context, todo: todo),
            onDelete: () => provider.delete(todo.id!),
          );
        },
      ),
    );
  }

  // ── Buka form tambah/edit ─────────────────────────────────────────────────
  Future<void> _openForm(BuildContext context, {Todo? todo}) async {
    final result = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => TodoFormSheet(todo: todo),
    );

    if (result == null || !context.mounted) return;

    final provider = context.read<TodoProvider>();
    //? mendapatkan instance provider untuk melakukan operasi tambah atau edit tugas berdasarkan hasil yang dikembalikan dari form.
    //? Jika result adalah objek Todo, kita akan memperbarui tugas yang sudah ada,
    //? sedangkan jika result adalah data baru (misalnya Map<String, dynamic>),
    //? kita akan menambahkan tugas baru ke dalam daftar.
    //? Dengan cara ini, kita bisa memberikan fitur tambah dan edit tugas yang mudah digunakan oleh pengguna, sehingga mereka

    if (todo == null) {
      // CREATE
      final data = result as Map<String, dynamic>;
      final success = await provider.add(
        title: data['title'] as String,
        description: data['description'] as String,
        priority: data['priority'] as Priority,
      );
      if (!success && context.mounted) {
        _showErrorSnackbar(context, provider.error ?? 'Gagal menambah tugas');
      }
    } else {
      // UPDATE
      final success = await provider.update(result as Todo);
      //? result di sini adalah objek Todo yang sudah diperbarui dari form,
      //? kita akan memanggil method update di provider untuk memperbarui tugas tersebut di database
      //? dan di daftar tugas yang ditampilkan.
      //? Dengan cara ini, kita bisa memberikan fitur edit tugas yang memungkinkan pengguna
      //? untuk mengubah detail tugas mereka dengan mudah.

      if (!success && context.mounted) {
        _showErrorSnackbar(
          context,
          provider.error ?? 'Gagal memperbarui tugas',
        );
      }
    }
  }

  // ── Menu aksi ────────────────────────────────────────────────────────────
  Future<void> _handleMenu(BuildContext context, String value) async {
    final provider = context.read<TodoProvider>();
    //? mendapatkan instance provider untuk melakukan operasi berdasarkan pilihan menu yang dipilih oleh pengguna.
    //? Misalnya, jika pengguna memilih untuk menghapus semua tugas yang sudah selesai,
    //? kita akan memanggil method deleteCompleted di provider, sedangkan jika pengguna memilih untuk memuat ulang data,
    //? kita akan memanggil method load di provider.
    //? Dengan cara ini, kita bisa memberikan fitur tambahan yang berguna kepada pengguna untuk mengelola tugas mereka dengan lebih baik melalui menu aksi.
    switch (value) {
      case 'clear_done':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Hapus semua tugas selesai?'),
            content: Text(
              '${provider.stats['done']} tugas selesai akan dihapus permanen.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Hapus'),
              ),
            ],
          ),
        );
        if (confirm == true && context.mounted) {
          await provider.deleteCompleted();
          //? memanggil method deleteCompleted di provider untuk menghapus semua tugas
          //? yang sudah selesai jika pengguna mengonfirmasi aksi tersebut.
          //? Dengan cara ini, kita bisa memberikan fitur pengelolaan tugas yang lebih baik
          //? kepada pengguna dengan memungkinkan mereka untuk membersihkan daftar tugas mereka
          //? dari tugas-tugas yang sudah selesai secara massal.
        }
        break;
      case 'reload':
        await provider.load();
        //? memanggil method load di provider untuk memuat ulang data tugas dari database.
        //? Dengan cara ini, kita bisa memberikan fitur penyegaran data kepada pengguna,
        //? sehingga mereka bisa memastikan bahwa mereka melihat data tugas yang paling up-to-date
        //? setelah melakukan perubahan atau jika terjadi masalah saat memuat data sebelumnya.
        break;
    }
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// ── Widget bantu ─────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final FilterType filter;

  const _EmptyView({required this.filter});

  @override
  Widget build(BuildContext context) {
    final messages = {
      FilterType.all: ('Belum ada tugas', 'Ketuk + untuk menambah tugas baru'),
      FilterType.active: (
        'Tidak ada tugas aktif',
        'Semua tugas sudah selesai!',
      ),
      FilterType.done: (
        'Belum ada yang selesai',
        'Selesaikan tugas untuk melihatnya di sini',
      ),
    };
    final (title, subtitle) = messages[filter]!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
