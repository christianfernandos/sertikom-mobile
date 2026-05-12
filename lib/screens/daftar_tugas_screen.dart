import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/todo_model.dart';
import '../widgets/todo_list_item.dart';

class DaftarTugasScreen extends StatefulWidget {
  const DaftarTugasScreen({super.key});

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

enum _Filter { semua, belum, selesai }

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  List<Todo> _todos = [];
  bool _loading = true;
  _Filter _filter = _Filter.semua;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    setState(() => _loading = true);
    try {
      final data = await DatabaseHelper.instance.getAllTodos();
      setState(() => _todos = data);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleSelesai(Todo todo, bool isSelesai) async {
    await DatabaseHelper.instance.updateTodoStatus(todo.id!, isSelesai);
    _hasChanges = true;
    await _loadTodos();
  }

  List<Todo> get _filtered {
    switch (_filter) {
      case _Filter.belum:
        return _todos.where((t) => !t.isSelesai).toList();
      case _Filter.selesai:
        return _todos.where((t) => t.isSelesai).toList();
      case _Filter.semua:
        return _todos;
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFC62828);
    const headerRed2 = Color(0xFFE53935);

    final total = _todos.length;
    final selesai = _todos.where((e) => e.isSelesai).length;
    final belum = total - selesai;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        // Jika user kembali setelah ada perubahan, kembalikan sinyal refresh.
        if (didPop && _hasChanges) {
          Navigator.of(context).pop(true);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('Daftar Tugas'),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: _loadTodos,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: Stack(
          children: [
            Container(
              height: 210,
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
                    child: _summaryCard(total: total, belum: belum, selesai: selesai),
                  ),
                  const SizedBox(height: 10),

                  // Filter chips.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterChip(
                            label: 'Semua',
                            selected: _filter == _Filter.semua,
                            onTap: () => setState(() => _filter = _Filter.semua),
                          ),
                          const SizedBox(width: 10),
                          _filterChip(
                            label: 'Belum',
                            selected: _filter == _Filter.belum,
                            onTap: () => setState(() => _filter = _Filter.belum),
                          ),
                          const SizedBox(width: 10),
                          _filterChip(
                            label: 'Selesai',
                            selected: _filter == _Filter.selesai,
                            onTap: () => setState(() => _filter = _Filter.selesai),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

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
                          : RefreshIndicator(
                              onRefresh: _loadTodos,
                              child: _filtered.isEmpty
                                  ? ListView(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        28,
                                        16,
                                        16,
                                      ),
                                      children: const [
                                        _EmptyState(),
                                      ],
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.only(top: 8),
                                      itemCount: _filtered.length,
                                      itemBuilder: (context, index) {
                                        final todo = _filtered[index];
                                        return TodoListItem(
                                          todo: todo,
                                          onToggleSelesai: (v) => _toggleSelesai(
                                            todo,
                                            v ?? false,
                                          ),
                                        );
                                      },
                                    ),
                            ),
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

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 92),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.fromBorderSide(
            BorderSide(color: Colors.white.withOpacity(0.25)),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.red.shade800 : Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _summaryCard extends StatelessWidget {
  final int total;
  final int belum;
  final int selesai;

  const _summaryCard({
    required this.total,
    required this.belum,
    required this.selesai,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withOpacity(0.25)),
      ),
      color: Colors.white.withOpacity(0.15),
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
              child: const Icon(
                Icons.list_alt_rounded,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total: $total • Belum: $belum • Selesai: $selesai',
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(
            Icons.inbox_rounded,
            size: 40,
            color: Colors.red.shade300,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Belum ada tugas',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: Colors.grey.shade900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tambahkan tugas baru dari menu Beranda.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
      ],
    );
  }
}
